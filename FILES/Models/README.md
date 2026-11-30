# Maia-2 Rapid CoreML asset

`Maia2Rapid.mlmodel` is an offline CoreML conversion of the official Maia-2
rapid checkpoint released by the CSSLab authors of *Maia-2: A Unified Model for
Human-AI Alignment in Chess* (NeurIPS 2024). Maia-2 was led by the University of
Toronto CSSLab with Microsoft Research and Cornell University coauthors.

- Paper: https://arxiv.org/abs/2409.20553
- Code: https://github.com/CSSLab/maia2
- Checkpoint: https://drive.google.com/uc?id=1gbC1-c7c0EQOPPAVpGWubezeEW8grVwc
- Upstream checkpoint SHA-256: `65aae8465eed5e65df66a24ea7370715579f9e5435098d06fe18bdb1e267e997`
- Bundled CoreML SHA-256: `a4631e9d0230a6a2c8d9dc5b796072fbef44155b5d5b00b17c06cbc56988cd1a`
- License: MIT, see `LICENSE-Maia2.txt`.
- Training config used for conversion: `Maia2Rapid.yaml`.

The conversion traced the official `MAIA2Model` with 18 input channels,
`selfElo`/`oppoElo` skill category ids, and 1,880 normalized move outputs. It
was saved as an iOS-targeted `neuralNetwork` spec and then linearly quantized to
16-bit weights so the app can bundle it without a download. The original
PyTorch checkpoint is not shipped in the IPA; users may still download it from
the Engines screen for provenance or updates.

The app compiles this `.mlmodel` to `Maia2Rapid.mlmodelc` during the IPA build
with `xcrun coremlc`, then loads it with CoreML on device. Inputs:

- `board`: float32 `[1, 18, 8, 8]`
- `selfElo`: int32 `[1]`
- `oppoElo`: int32 `[1]`
- output `move`: float32 `[1, 1880]`

Online Maia play is optional. Set an HTTPS endpoint in the Engines screen that
accepts `POST` JSON `{"fen": "...", "selfElo": 1200, "oppoElo": 1200}` and
returns either `{"move": "e2e4"}` or plain `e2e4`. A bearer token can be stored
in the same screen. If the endpoint is missing or fails, bots fall back to the
bundled offline model.
