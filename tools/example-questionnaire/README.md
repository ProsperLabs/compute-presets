# Example questionnaire

A placeholder: three questions, to show how a tool preset is written and to try the path from a merged preset to a
running tool. It runs the reviewed questionnaire image, by its digest, on the shared tools host, at
`example-questionnaire.prosperlabs.ai` once an administrator starts it.

- **Data class P1.** It asks for no personal information; its introduction says so.
- **Keeping.** The answers stay on the tool's own volume until the tool is removed. Export them first from the tool's
  page in the console.
- **Closes** on 30 June 2027. After that day the console refuses this version, and the tool's page says why; change
  `closes` in a pull request to keep it.
