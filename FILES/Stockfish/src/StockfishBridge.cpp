#include "engine.h"
#include "misc.h"
#include "search.h"
#include "uci.h"

#include <cstdlib>
#include <cstring>
#include <mutex>
#include <sstream>
#include <string>
#include <type_traits>

namespace {

std::mutex stockfishMutex;

Stockfish::Engine& sharedEngine() {
    static Stockfish::Engine engine;
    static bool listenersInstalled = false;
    if (!listenersInstalled) {
        engine.set_on_verify_network([](std::string_view) {});
        engine.set_on_start([]() {});
        engine.set_on_update_no_moves([](const Stockfish::Engine::InfoShort&) {});
        engine.set_on_update_full([](const Stockfish::Engine::InfoFull&) {});
        engine.set_on_iter([](const Stockfish::Engine::InfoIter&) {});
        listenersInstalled = true;
    }
    return engine;
}

char* duplicateString(const std::string& text) {
    char* buffer = static_cast<char*>(std::malloc(text.size() + 1));
    if (!buffer)
        return nullptr;
    std::memcpy(buffer, text.data(), text.size());
    buffer[text.size()] = '\0';
    return buffer;
}

int scoreCentipawns(const Stockfish::Score& score, const Stockfish::Position& position) {
    if (score.is<Stockfish::Score::Mate>()) {
        int plies = score.get<Stockfish::Score::Mate>().plies;
        return plies >= 0 ? 30000 - plies : -30000 - plies;
    }
    if (score.is<Stockfish::Score::Tablebase>())
        return 30000;

    int raw = score.get<Stockfish::Score::InternalUnits>().value;
    return Stockfish::UCIEngine::to_cp(raw, position);
}

}  // namespace

extern "C" {

const char* sf_analyze(const char* fen, int elo, int depth, int movetime) {
    std::lock_guard<std::mutex> lock(stockfishMutex);
    if (!fen)
        return duplicateString("error|no fen|0|");

    std::string fenText(fen);
    Stockfish::Position parsed;
    if (parsed.set(fenText, false).has_value())
        return duplicateString("error|invalid fen|0|");

    auto& engine = sharedEngine();
    int clampedElo = elo < Stockfish::Search::Skill::LowestElo ? Stockfish::Search::Skill::LowestElo : elo;
    if (clampedElo > Stockfish::Search::Skill::HighestElo)
        clampedElo = Stockfish::Search::Skill::HighestElo;

    auto setOption = [&](const std::string& name, const std::string& value) {
        std::istringstream command("name " + name + " value " + value);
        engine.get_options().setoption(command);
    };
    setOption("Threads", "1");
    setOption("Hash", "16");
    setOption("MultiPV", "1");
    setOption("UCI_LimitStrength", "true");
    setOption("UCI_Elo", std::to_string(clampedElo));
    setOption("Skill Level", "20");

    if (engine.set_position(fenText, {}).has_value())
        return duplicateString("error|invalid fen|0|");

    std::string bestMove;
    std::string principalVariation;
    int centipawns = 0;
    int completedDepth = 0;

    engine.set_on_update_full([&](const Stockfish::Engine::InfoFull& info) {
        if (info.depth <= completedDepth)
            return;
        completedDepth = info.depth;
        centipawns = scoreCentipawns(info.score, parsed);
        principalVariation = std::string(info.pv);
    });
    engine.set_on_bestmove([&](std::string_view best, std::string_view pv) {
        bestMove = std::string(best);
        if (!pv.empty())
            principalVariation = std::string(pv);
    });

    Stockfish::Search::LimitsType limits;
    limits.depth = depth > 0 ? depth : 4;
    limits.movetime = movetime > 0 ? movetime : 120;

    engine.go(limits);
    engine.wait_for_search_finished();

    if (bestMove.empty() || bestMove == "(none)")
        return duplicateString("error|no move|0|");

    std::string result = bestMove + "|" + std::to_string(centipawns) + "|"
                       + std::to_string(completedDepth) + "|" + principalVariation;
    return duplicateString(result);
}

const char* sf_version() {
    return duplicateString(Stockfish::engine_info(true));
}

void sf_free(const char* pointer) {
    std::free(const_cast<char*>(pointer));
}

}  // extern "C"
