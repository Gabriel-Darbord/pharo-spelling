# Changelog

## Unreleased

- Read the affix and word files of Hunspell dictionaries, with their encodings, the
  four kinds of flags, and aliases. A wrong line is remembered with its file and line.
- Check a word with its affixes, letter case, forbidden words, break points,
  conversions, and as a compound word.
- Suggest right words for a wrong one of up to 100 characters.
- Find the stems, the analyses and the forms of a word.
- Hold the words in a compact trie.
- Find the wrong words of a text with their places, and keep a personal word list.
- Check Pharo code: comments, strings, and the words inside names.
- Show the wrong words of Pharo code in a window, which looks for suggestions in the
  background and replaces a word after a click.
- Compare the library with the test files of Hunspell and with its program.
