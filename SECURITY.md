# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability, please report it responsibly:

1. **Do not** open a public issue
2. Email security concerns to: security@agnos.org
3. Include a detailed description and reproduction steps
4. Allow 90 days for a fix before public disclosure

## What to expect

shabda takes text of any length and any bytes as untrusted. No text may make it read or write outside
its buffers, crash, hang, take time or memory out of proportion to its length, or damage what it keeps
for the next call. A text that does is a vulnerability. A wrong pronunciation is not.

These are the caller's:

- **The length of a text, and the length of the speech it asks for.** The README's
  [Text from outside](README.md#text-from-outside) says what a byte can cost.
- **What a program does without memory.** A conversion that is refused some returns an error, as it does for a text of more
  than 256 MB, and `shabda_g2p_new` returns 0. A function with no error to return ends the process with status 1
  ([the guide on errors](docs/guides/error-handling.md)).
- **SSML, options, inventories and phoneme lists** are taken to come from the program itself. They are
  held to the same rules, but a document may ask for pauses of days.

The last audit is [docs/audit/2026-12-25-audit.md](docs/audit/2026-12-25-audit.md). CI runs its regression
tests, which time long words, and `cyrius fuzz`, which holds what a byte of text may give and take.

## Supported Versions

| Version | Supported |
|---------|-----------|
| The latest 3.x release | Yes |
