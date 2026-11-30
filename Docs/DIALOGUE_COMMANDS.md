# Berwick Saga dialogue commands

This reference covers the 49 command headers found in 8,388 English v2.3 message entries read by Workshop. These comprise 42 opcodes in 5,604 `msg/evmNNNN.ar` dialogue entries and four additional opcodes in the guide messages. The inventory also includes the mission and event-item archives Workshop reads. Help and hint archives and the event bytecode in `e000NNNN.dat` are outside this scan.

Message commands begin with a little-endian 16-bit word. Its high byte identifies the operation and its low byte gives the number of following 16-bit argument words. `B402 0054 0002`, for example, occupies six bytes. Workshop renders it as `{B4:84,2}`. The game can interpret an argument as signed or unsigned depending on the command. CLIBSTool writes many of these commands as `■` and preserves their bytes in `Squares.txt`. Its placeholder boundaries can differ from the engine’s command boundaries.

## Confirmed and partly understood commands

| Header | Parameter count | Name | Workshop form | Meaning and evidence |
| --- | ---: | --- | --- | --- |
| `8001` | 1 | `Pause` | `{80:n}` | Pause before continuing text. CLIBSTool writes `●[n]`. |
| `8100` | 0 | `EndMessage` | `{81}` | End the current message. CLIBSTool writes the dashed divider. |
| `8200` | 0 | `ContinuePage` | `{82}` | Continue on another page in the same window. Seen after `{81}` when the same speaker continues. |
| `8300` | 0 | `NewLine` | `{83}` | Line break. Both tools display it as a newline. |
| `8401` | 1 | `SetTypingSpeed` | `{84:n}` | Text reveal speed. Increasing `3` to `15` slowed the Priest’s letters. Case at `0x00313CF8` stores `1/n` for positive values. |
| `8E01` | 1 | `SetPortrait` | `{8E:portrait}` | Set the raw portrait ID and clear the speaker name. Replacing Lebough’s `{A4:1291}` with the direct portrait path and ID `427` retained his portrait without the nameplate. |
| `9102` | 2 | `PlayAudio` | `{91:wav,n}` | Play `sound/wavNNN.wav` as dialogue audio. On the traced playback path, `n=1` plays once and other values set the loop flag. |
| `9503` | 3 | `SetTextColor` | `{95:r,g,b}` | Set text color. CLIBSTool displays `<[r,g,b]`. |
| `9500` | 0 | `ResetTextColor` | `{95}` | Restore the default text color. CLIBSTool displays `>`. |
| `9900` | 0 | `SelectUpperWindow` | `{99}` | Select the upper dialogue window. |
| `9A00` | 0 | `SelectLowerWindow` | `{9A}` | Select the lower dialogue window. |
| `9C00` | 0 | `CloseDialogueWindow` | `{9C}` | Close the dialogue window. |
| `A001` | 1 | `SetWindowWidth` | `{A0:n}` | Window width. The handler maps `0`–`5` to `155`, `205`, `265`, `305`, `355`, and `408` game pixels. The fallback is `455`, used by `6`. Changing `6` to `0` narrowed the Priest’s window on replay. |
| `A201` | 1 | `SetPlacementMode` | `{A2:n}` | Window placement mode. Changing `1` to `0` moved the Priest’s window upward. The full mode behavior is only partly mapped. |
| `A401` | 1 | `SetSpeaker` | `{A4:id}` | Select the displayed portrait and speaker name. For example, `1314` is the Priest and `83` is Reese. See [faces.txt](../faces.txt). |
| `AB01` | 1 | `SetRegisteredSpeaker` | `{AB:slot}` | Look up the actor ID registered in the given slot and use the same portrait and name routine as `A401`. In Arina's greeting, changing the resolved ID from `344` to `83` replaced her name and portrait with Reese's. |
| `AC01` | 1 | `SetTextInset` | `{AC:n}` | Set the text’s top inset. Changing `0` to `1` moved the text down about one line without moving the window. |
| `AD01` | 1 | `SetTypingDelay` | `{AD:n}` | Delay before text appears. Changing `40` to `600` left an already-open window blank visibly longer. The handler stores the value for the dialogue countdown. |
| `B201` | 1 | `SetOverlapCheck` | `{B2:n}` | Set the two-window overlap flag. `0` skips the rectangle-overlap check, and a nonzero value enables it when actor-relative placement is active. The exact visual result can depend on the scene layout. |
| `B402` | 2 | `SetActorDirection` | `{B4:id,dir}` | Change the facing direction of a town actor. The first word is an unsigned actor ID and the second a signed direction value. Verified by disassembly. The special-looking argument `9900` has no verified visual meaning. |
| `B401` | 1 | `SetActorDirection` | `{B4:n}` | One-word form. The traced dialogue handler skips the town direction call when fewer than two argument words are available. Any separate behavior for this form is unverified. |
| `B701` | 1 | `InsertPrice` | `{B7:slot}` | Insert the registered number as decimal digits. In slot 7, changing register `0` from `850` to `1234` changed Kramer's displayed fee. The script supplies the following `D`. |
| `B800` | 0 | `ShowYesNo` | `{B8}` | Show a two-option Yes/No choice. The handler at `0x00315150` sets up two selectable entries containing the fixed strings “Yes” and “No”. Adding this command to Kramer's dialogue displayed those two choices inside the bubble. |
| `B901` | 1 | `InsertLiteralText` | `{B9:slot}` | Insert a string from the registered inline string buffer. The renderer at `0x00316380` reads one of five 65-byte strings starting at `0x0052D790`. Replacing Kramer's number command with `{B9:0}` and registering `TEST` displayed “My fee's TESTD.” The [original mercenary prompt](../Script/2435.msg.txt#L58) also uses slot `0`. Its registered text remains unverified in replay. |
| `BA01` | 1 | `SetWindowAnchor` | `{BA:slot}` | Anchor the window to a participant slot. Changing `0` to `1` moved the Priest’s window and pointer while keeping the portrait and name. |
| `BD01` | 1 | `InsertRegisteredText` | `{BD:slot}` | Insert text from a registered text object. Arina's tavern greeting uses slot `0` for the name “Czene”. Skipping the handler removed the word from the sentence while leaving Arina's portrait and name visible. |

The replay tests used PCSX2 1.6.0 and the English v2.3 save made before `msg/evm0360.ar:101` began. The same entry is [file `101` in `Script/2408.msg.txt`](../Script/2408.msg.txt#L367). The pause, color, and window markers are also documented in [CLIBSTool’s exporter](../Sources/CLIBSTool/TuBS/ExportScript.cs).

## Chapter 3 debrief with Lebough

The English v2.3 save from before the debrief replayed in an isolated PCSX2 2.8.2 instance. The opening text has byte-identical copies at `5101` and `5121`. The replay subsequently showed the different reward text from `5102`, identifying the `5101` branch. See [the opening](../Script/2428.msg.txt#L2270) and [the follow-up](../Script/2428.msg.txt#L2284) in `msg/evm0160.ar`. Both blocks use 13 distinct operation codes, all previously identified.

One-change replays reproduced the expected effects. `{A0:0}` narrowed the bubble, `{84:15}` slowed the letters, and `{AD:600}` kept the bubble blank after it appeared. `{A2:0}` moved the whole bubble up. `{BA:1}` moved the bubble and its pointer toward Reese while Lebough’s name and portrait stayed visible.

| Other entry in the archive | Command | Evidence |
| --- | --- | --- |
| [`2501`](../Script/2428.msg.txt#L1910) | `{8E:536}` | At `0x00313DC8` the handler clears the name object and forwards the raw portrait argument to `0x00316D20`. The test debrief used the same path with raw ID `427`, resolved from normal actor ID `1291`, and showed Lebough’s portrait without his nameplate. When given raw `1291` it showed neither. |
| [`2501`](../Script/2428.msg.txt#L1910) | `{91:7,1}` | `0x00316AB0` formats `sound/wav007.wav`. The fallback playback path passes the second argument through `0x00231630` and sends `(n != 1)` to the audio stream opened at `0x001048D0`. The stream stores that flag at offset `+4` and checks it at end of file to decide whether to rewind. Verified statically. |
| [`5001`](../Script/2428.msg.txt#L2489) | `{B2:0}` | `0x003147A0` updates bit `0x10` at dialogue-state offset `+3`. The positioning routine at `0x0031782C` reads it. With the bit set, `0x00317898` checks the two window rectangles for overlap before adjusting the other window. Verified statically. |

## Chapter 3 battle opening in Slot 2

The English v2.3 Slot 2 save is early enough to replay the opening of [The Three Priests](../Script/14/smenui.ar.txt#L10). On PCSX2 2.8.2, Orbel's lower window opened automatically about three seconds into the replay. The live message buffer matched [`msg/evm0160.ar:601`](../Script/2428.msg.txt#L933) byte for byte. Entry `1` opens with the same line but uses the upper window.

The seven `■` before Orbel's first line correspond to these seven records under [`<601>` in Squares.txt](../DATA3/2428/Squares.txt#L130).

| Square | Workshop form | Name | Effect in the opening |
| ---: | --- | --- | --- |
| 1 | `{A2:1}` | `SetPlacementMode` | Use placement mode `1` for the battle dialogue. |
| 2 | `{84:3}` | `SetTypingSpeed` | Reveal the letters at speed setting `3`. |
| 3 | `{AD:40}` | `SetTypingDelay` | Wait for the opening countdown before showing letters. |
| 4 | `{9A}` | `SelectLowerWindow` | Select the lower dialogue window. |
| 5 | `{BA:0}` | `SetWindowAnchor` | Place the pointer at participant slot `0`. |
| 6 | `{A0:6}` | `SetWindowWidth` | Use the full 455-pixel window. |
| 7 | `{A4:948}` | `SetSpeaker` | Display Orbel's portrait and name. |

Entry `601` pairs anchor slots `0`, `1`, `2`, and `3` with Orbel, Sakhalin, Grimm, and Reese respectively. In a second replay, forcing `{BA}` to use slot `1` moved the opening bubble and its pointer toward another unit while Orbel's name and portrait stayed visible. The unmodified replay showed the first page and waited for input. The other speaker and anchor pairs were read from the complete message buffer.

The rest of the entry uses six additional headers already in the table. They are `Pause`, `EndMessage`, `ContinuePage`, `NewLine`, `SelectUpperWindow`, and `CloseDialogueWindow`. A scan of the other entries in the same message archive also found only documented headers.

## Town dialogue in slots 3–7

The English v2.3 saves were replayed on PCSX2 2.8.2.

| Slot | Scene | Message and evidence |
| ---: | --- | --- |
| 3 | Peji's spear shop | `msg/evm0003.ar`, [entries `5`](../Script/2446.msg.txt#L25) and [`7`](../Script/2446.msg.txt#L35) are byte-identical for the greeting. Both contain `B001`, `8D01`, `A601`, `AB01`, `8401`, and a line break. The replay trace did not hit the general dialogue cases for `B001`, `8D01`, or `A601`. Forcing their values in those cases produced no visible change. |
| 4 | Arina greets Czene in the tavern | [`msg/evm1302.ar:4`](../Script/2358.msg.txt#L23). `{AB:2}` selects Arina and `{BD:0}` inserts Czene. Forcing the width to setting `0` narrowed the window. Redirecting `{99}` to `{9A}` moved the window down and put the portrait on the left. |
| 5 | Clifford quotes his hiring fee | [`msg/evm0004.ar:116`](../Script/2445.msg.txt#L694). `{B7:0}` inserts `2800`. Advancing opens the separate hiring menu. |
| 6 | Valery introduces the bounty list | [`msg/evm1402.ar:124`](../Script/2357.msg.txt#L179). `{AB:0}` selects Valery. Advancing closes his window and opens the wanted posters. |
| 7 | Kramer quotes his hiring fee | [`msg/evm0004.ar:41`](../Script/2445.msg.txt#L295). `{B7:0}` reads `850` from the same register as Clifford's fee. Advancing closes the window and returns to the guild room. |

In the English executable, `AB01` starts at `0x00313F48` and reads the actor table at `0x0052D710` before calling the shared speaker routine at `0x00316BF0`. `B701` formats the number table at `0x0052D390` in `0x003165A0`. `BD01` resolves and renders a text object from `0x0052D3E0` in `0x00315EE0`. The three separate values explain how a line can display a speaker's portrait, address someone else by name, and include a changing price.

## `B402` and the apparent upper-window marker

The English ISO contains this sequence at byte `0x1D0` of `msg/evm0360.ar:1301`. The unpacked `DATA3/2408/1301` has the same bytes.

```text
B402 0054 9900  BA01 0001  A001 0006  A401 0054
```

Here `0054` is actor ID `84`, which the scene uses for Ward. The game consumes `9900` as the second `B402` argument, giving signed value `-26368`. As a standalone header, `9900` selects the upper window. At this position it is part of the direction command. The exporter’s generic `Squares.txt` fallback stores four bytes for the first `■`, then processes `9900` on its own. This explains why the [CLIBSTool script](../Script/2408.msg.txt#L1096) labels the next block `Upper Window` while Workshop displays `{B4:84,39168}`. Workshop shows the same direction bits as unsigned decimal.

The English v2.3 dialogue scan found `B402` 271 times. The second word was `0` in 55 cases, `2` in 49, `3` in 74, and `5` in 91. The remaining two have `9900`, in `evm0360.ar:1301` and `:1303`. Those two may be malformed script data. The scan does not establish whether the value was intentional or what the player sees when it is used. Preserve the original words until that scene is tested.

| Runtime address | What to check in the disassembly |
| --- | --- |
| `0x0012EA70`, `0x0012EC10` | Read the low header byte as the argument count and advance past the header and its argument words. |
| `0x00313B30`–`0x00313B34` | Dispatch opcode `0x34` (the high byte `0xB4` with the control bit removed) to `0x00314C48`. |
| `0x00314C68`–`0x00314C94` | Gate the town call on two arguments. Load the actor with `lhu`, load the direction with `lh`, and call `0x00541B00`. |
| `0x00541B00` | Find the town actor by ID. If the actor is occupied, queue the new direction via `0x00534100`. Otherwise apply it via `0x005344E0`, which stores the direction in the actor record. Direction `8` preserves the current direction on that immediate path. |
| `0x005417C0` | Named event command `SetPeopleDirection` (`0x440`). It computes a direction from two actors’ positions, then calls the same queue or apply routines as `B402`. |

The town overlay loads at `0x00533200`. The `B402` callee is at file offset `0xE900` in module `15`. Its opening instructions agree between English save RAM and [the Japanese module captured by the translation project](../BinaryTexts/Source/15). The argument handling was traced statically. The on-screen effect of `9900` in entries `1301` and `1303` remains untested.

## Headers with unverified meanings

Counts cover all 8,388 scanned entries. The examples use Workshop’s archive and entry keys. `▲` is a CLIBSTool marker for `AE00` whose visual effect remains unverified.

| Header | Parameter count | Uses | Example entry |
| --- | ---: | ---: | --- |
| `8901` | 1 | 2 | `msg/evm0001.ar:1` |
| `8902` | 2 | 9 | `msg/evm0003.ar:2` |
| `8D01` | 1 | 107 | `msg/evm0001.ar:1` |
| `9001` | 1 | 3 | `msg/evm0827.ar:406` |
| `9201` | 1 | 2 | `msg/evm3007.ar:2006` |
| `9301` | 1 | 77 | `msg/evm0190.ar:2401` |
| `9801` | 1 | 3 | `msg/evm0001.ar:3` |
| `9E02` | 2 | 1 | `msg/evm1204.ar:10` |
| `A500` | 0 | 2 | `msg/evm0210.ar:3001` |
| `A601` | 1 | 87 | `msg/evm0003.ar:1` |
| `A701` | 1 | 118 | `msg/guidemsg.ar:yesno_debug_mode` |
| `A801` | 1 | 130 | `msg/guidemsg.ar:yesno_debug_mode` |
| `A901` | 1 | 57 | `msg/guidemsg.ar:yesno_debug_mode` |
| `AA01` | 1 | 68 | `msg/guidemsg.ar:yesno_debug_mode` |
| `AE00` | 0 | 56 | `msg/evm0007.ar:1` |
| `AF01` | 1 | 82 | `msg/evm0210.ar:2204` |
| `B001` | 1 | 94 | `msg/evm0003.ar:0` |
| `B101` | 1 | 101 | `msg/evm0410.ar:4051` |
| `B504` | 4 | 1 | `msg/evm0210.ar:3001` |
| `B602` | 2 | 1 | `msg/evm0210.ar:3001` |
| `BC01` | 1 | 20 | `msg/evm0003.ar:24` |
| `C001` | 1 | 3 | `msg/evm0003.ar:0` |
| `C101` | 1 | 17 | `msg/evm0003.ar:420` |
