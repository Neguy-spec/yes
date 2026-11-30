#include "bitboard.h"
#include "endgame.h"
#include "evaluate.h"
#include "misc.h"
#include "position.h"
#include "psqt.h"
#include "search.h"
#include "syzygy/tbprobe.h"
#include "thread.h"
#include "tt.h"
#include "uci.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <sstream>
#include <string>
#include <type_traits>

namespace {

std::mutex stockfishMutex;

void ensureInitialized() {
    static bool initialized = false;
    if (initialized)
        return;

    Stockfish::UCI::init(Stockfish::Options);
    Stockfish::Tune::init();
    Stockfish::PSQT::init();
    Stockfish::Bitboards::init();
    Stockfish::Position::init();
    Stockfish::Bitbases::init();
    Stockfish::Endgames::init();
    Stockfish::Threads.set(1);
    Stockfish::Search::clear();
    Stockfish::Eval::NNUE::init();
    initialized = true;
}

char* duplicateString(const std::string& text) {
    char* buffer = static_cast<char*>(std::malloc(text.size() + 1));
    if (!buffer)
        return nullptr;
    std::memcpy(buffer, text.data(), text.size());
    buffer[text.size()] = '\0';
    return buffer;
}

int scoreCentipawns(Stockfish::Value value) {
    std::string text = Stockfish::UCI::value(value);
    std::size_t mate = text.find("mate");
    if (mate != std::string::npos) {
        int plies = std::abs(std::atoi(text.c_str() + mate + 4));
        return text.rfind('-', mate) != std::string::npos ? -30000 + plies : 30000 - plies;
    }
    const char* digits = text.c_str();
    if (text.rfind("cp ", 0) == 0)
        digits += 3;
    return std::atoi(digits);
}

}  // namespace

extern "C" {

const char* sf_analyze(const char* fen, int elo, int depth, int movetime) {
    std::lock_guard<std::mutex> lock(stockfishMutex);
    if (!fen)
        return duplicateString("error|no fen|0|");

    ensureInitialized();

    std::string fenText(fen);
    Stockfish::StateInfo state;
    Stockfish::Position position;
    position.set(fenText, false, &state, Stockfish::Threads.main());

    Stockfish::Options["Threads"]   = std::string("1");
    Stockfish::Options["Hash"]      = std::string("16");
    Stockfish::Options["MultiPV"]   = std::string("1");
    Stockfish::Options["Skill Level"] = std::string("20");
    if (elo > 0) {
        int clamped = elo < 1320 ? 1320 : elo;
        if (clamped > 3190)
            clamped = 3190;
        Stockfish::Options["UCI_LimitStrength"] = std::string("true");
        Stockfish::Options["UCI_Elo"]           = std::to_string(clamped);
    } else {
        Stockfish::Options["UCI_LimitStrength"] = std::string("false");
    }

    Stockfish::Search::LimitsType limits;
    limits.depth = depth > 0 ? depth : 4;
    if (depth <= 0)
        limits.movetime = movetime > 0 ? movetime : 120;

    Stockfish::StateListPtr states(new std::deque<Stockfish::StateInfo>(1));
    Stockfish::Threads.start_thinking(position, states, limits);
    Stockfish::Threads.main()->wait_for_search_finished();

    auto& rootMoves = Stockfish::Threads.main()->rootMoves;
    if (rootMoves.empty())
        return duplicateString("error|no move|0|");

    std::string bestMove = Stockfish::UCI::move(rootMoves[0].pv[0], false);
    if (bestMove.empty() || bestMove == "(none)")
        return duplicateString("error|no move|0|");

    std::string pv;
    for (std::size_t i = 0; i < rootMoves[0].pv.size(); ++i) {
        if (i)
            pv += ' ';
        pv += Stockfish::UCI::move(rootMoves[0].pv[i], false);
    }

    std::string result = bestMove + "|" + std::to_string(scoreCentipawns(rootMoves[0].score)) + "|"
                       + std::to_string(Stockfish::Threads.main()->completedDepth) + "|" + pv;
    return duplicateString(result);
}

const char* sf_version() {
    return duplicateString(Stockfish::engine_info(true));
}

void sf_free(const char* pointer) {
    std::free(const_cast<char*>(pointer));
}

}  // extern "C"
