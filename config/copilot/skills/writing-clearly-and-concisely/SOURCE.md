# Installed source and attribution

- Selected source: https://github.com/softaworks/agent-toolkit/tree/3027f20f3181758385a1bb8c022d4041dfb4de84/dist/plugins/writing-clearly-and-concisely/skills/writing-clearly-and-concisely
- Resolved repository revision: `3027f20f3181758385a1bb8c022d4041dfb4de84`
- Installed on: 2026-12-10
- All eight files in the selected skill directory are copied byte-for-byte,
  including its README, SKILL, and six reference files. No upstream skill
  instructions or reference content were rewritten.
- `upstream-files.json` records upstream Git blob IDs and sizes, including the
  repository-root license copied as `LICENSE`.
- Local additions are this source record, the manifest, the repository-root
  `LICENSE`, and `LICENSE.original-skill` preserving the original author's
  MIT notice. These additions do not alter skill behavior.

## Licensing and sources

The selected repository's MIT license is preserved in `LICENSE`
(Copyright 2026 Leonardo Flores). Its README attributes the original skill to
Josh Thomas at https://github.com/joshuadavidthomas/agent-skills under MIT;
that repository's license blob
`74d5cc2c1435df5d011d78a0c511da90700b90de` is preserved in
`LICENSE.original-skill` (Copyright 2025 Josh Thomas).

The upstream README also credits https://github.com/obra/the-elements-of-style
and William Strunk Jr.'s 1918 *The Elements of Style*. The five files under
`elements-of-style` retain the selected upstream edition and its wording.

`signs-of-ai-writing.md` is an upstream Markdown adaptation of
[Wikipedia:Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing),
by its [Wikipedia contributors](https://en.wikipedia.org/w/index.php?title=Wikipedia:Signs_of_AI_writing&action=history).
Wikipedia text is available under
[Creative Commons Attribution-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-sa/4.0/).
That reference retains its CC BY-SA terms; the repository's MIT notice does not
relicense Wikipedia material. It was copied unchanged from the selected Git
revision; the precise Wikipedia revision used by upstream was not specified.
Upstream converted/adapted it into Markdown. No linked images or external
articles were downloaded as part of this installation.

## Behavior caveats

The upstream skill suggests dispatching a subagent when context is tight.
That suggestion is preserved, not executed or made mandatory by installation.
Its reference files contain historical writing advice and Wikipedia-specific
examples; they do not override the invoking agent's higher-priority
instructions, current user preferences, or tool permissions.
