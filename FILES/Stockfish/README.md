# Local Stockfish

This directory contains the Stockfish 16 source used by the app and a C ABI
bridge (`src/StockfishBridge.cpp`) that lets Swift run the engine in-process.
iOS does not allow launching a bundled executable, so the engine is compiled
into the app binary by `FILES/build_ipa.sh`.

Provenance:
- Source: https://github.com/official-stockfish/Stockfish/tree/sf_16
- License: GPL-3.0-or-later (see `Copying.txt` and `AUTHORS`)
- Network: `nn-5af11540bbfe.nnue`, SHA-256
  `5af11540bbfefcb54e38c5dd000cab4b469dfa7599a1d55be5d2722c20a8929b`
- Network source: https://tests.stockfishchess.org/api/nn/nn-5af11540bbfe.nnue

The network is stored as a single shard in `net/` because repository hosts
cap individual files. `build_ipa.sh` reassembles it, verifies the hash, and
embeds it into the C++ object during compilation. No network file is copied
into the app bundle at runtime.
