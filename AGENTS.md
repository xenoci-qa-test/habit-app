CI rules
- Run the tests before you push. Push finished changes, not every attempt.
- Keep one task in one pull request.
- Do not delete, skip or filter out tests to make a check pass.
- Do not lower MIN_TESTS or raise timeout-minutes. Ask first.
- Do not change files under .github/workflows unless the task asks for it.
- Do not print environment variables or secrets, in any encoding.
- When you report a result, give the number of tests that passed.
