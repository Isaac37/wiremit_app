# AI use

I used Claude (Anthropic) as an assistant during this practical. Each entry says what it did and what I did myself.

## 2026-12-16: Mock data generator
- **File:** `tool/generate_dashboard.dart`, which writes `assets/mock/dashboard.json`
- **AI did:** wrote the generator script from the brief's sample data (Rudo Moyo, USD 1,240.50, Wiremit Visa 4417, 08/29), using a fixed seed (`Random(4417)`) so 1,000 activity items are the same on every run.
- **Why a generator, not hand-written JSON:** the brief asks for *seeded* items, and a script is reproducible and easy to change.

