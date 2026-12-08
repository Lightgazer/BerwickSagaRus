# Berwick Saga dialogue commands

The English v2.3 ISO scan found 49 distinct headers in 8,388 message entries. This covers dialogue, guide, mission, and event-item messages. It excludes help and hint archives and event bytecode in `e000NNNN.dat`.

Each command starts with a little-endian 16-bit header. The high byte identifies the operation and the low byte gives the number of following 16-bit parameter words. In this reference, `{B4:84,2}` stands for the words `B402 0054 0002`. Signedness depends on the operation.

CLIBSTool writes many commands as `■` and stores bytes in `Squares.txt`. Use the original message bytes to check command boundaries. For example, `9102 0055 0001` is one audio command with two parameters, even when CLIBSTool displays it as `■あ`.

## Confirmed and partly understood commands

| Header | Parameter count | Name | Syntax | Meaning and evidence |
| --- | ---: | --- | --- | --- |
| `8001` | 1 | `Pause` | `{80:n}` | Pause before continuing text. CLIBSTool writes `●[n]`. |
| `8100` | 0 | `EndMessage` | `{81}` | End the current message. CLIBSTool writes the dashed divider. |
| `8200` | 0 | `ContinuePage` | `{82}` | Continue on another page in the same window. Seen after `{81}` when the same speaker continues. |
| `8300` | 0 | `NewLine` | `{83}` | Line break. CLIBSTool displays it as a newline. |
| `8401` | 1 | `SetTypingSpeed` | `{84:n}` | Text reveal speed. Increasing `3` to `15` slowed the Priest’s letters. Case at `0x00313CF8` stores `1/n` for positive values. |
| `8901` | 1 | `ScreenBackground` | `{89:id}` | Load the full-screen event background `ebg/ebgNNN.ar`. This one-word form uses transition duration `60`. An insertion in Kramer’s line replaced the room with background `136`, which appeared white. |
| `8902` | 2 | `ScreenBackground` | `{89:id,frames}` | Two-word form with an explicit transition duration. A negative duration falls back to `60`. Background `136` covered the room much sooner with `15` than with `240`. |
| `8D01` | 1 | `SetPortraitSide` | `{8D:n}` | Choose the side of the panel used for the portrait. `0` selects the left-hand placement and a nonzero value selects the right-hand placement in the traced renderer. Verified by disassembly and by replaying Kramer with `0` and `1`. |
| `8E01` | 1 | `SetPortrait` | `{8E:portrait}` | Set the raw portrait ID and clear the speaker name. Replacing Lebough’s `{A4:1291}` with the direct portrait path and ID `427` retained his portrait without the nameplate. |
| `9001` | 1 | `SwapPortrait` | `{90:portrait}` | Set a raw portrait ID through an alternate update path. Depending on the current portrait state, it stores the ID for the active update or clears the name object and calls the shared portrait setup. Inserting `427` in place of `AB01` showed Lebough in Kramer’s line. |
| `9102` | 2 | `PlayAudio` | `{91:wav,n}` | Play `sound/wavNNN.wav` as dialogue audio. On the traced playback path, `n=1` plays once and other values set the loop flag. |
| `9201` | 1 | `PlayMusic` | `{92:bgm}` | Start a background music track on the main music channel. The lookup uses `sound/bgmNNN.ar`. The one-argument form uses transition value `1`, and an unavailable ID falls back to `1`. On replay, inserting `43` and `59` set the music channel’s active track to the corresponding ID. |
| `9301` | 1 | `SetNameplateText` | `{93:textId}` | Replace the nameplate text by resource ID. The command can be deferred until the portrait is ready. With `1369`, Kramer’s nameplate became “Soldier” and his portrait stayed visible. |
| `9500` | 0 | `ResetTextColor` | `{95}` | Restore the default text color. CLIBSTool displays `>`. |
| `9503` | 3 | `SetTextColor` | `{95:r,g,b}` | Set text color. CLIBSTool displays `<[r,g,b]`. |
| `9801` | 1 | `TriggerSceneCue` | `{98:cue}` | Pass the signed cue number to the scene’s registered callback during rendering, if one is registered. A diagnostic callback received the inserted cue `2` on replay. The opening-sequence callback sets the corresponding bit for values `0`–`127`. The visual result of each opening cue remains unverified. |
| `9900` | 0 | `SelectUpperWindow` | `{99}` | Select the upper dialogue window. |
| `9A00` | 0 | `SelectLowerWindow` | `{9A}` | Select the lower dialogue window. |
| `9C00` | 0 | `CloseDialogueWindow` | `{9C}` | Close the dialogue window. |
| `9E02` | 2 | `SetWindowPosition` | `{9E:x,y}` | Store a signed X/Y override for the next eligible window layout update. The renderer copies it into the window rectangle when layout mode is `1`. On replay, `{9E:200,90}` wrote those values to the pending position fields while the visible rectangle stayed at its original position. |
| `A001` | 1 | `SetWindowWidth` | `{A0:n}` | Window width. The handler maps `0`–`5` to `155`, `205`, `265`, `305`, `355`, and `408` game pixels. The fallback is `455`, used by `6`. Changing `6` to `0` narrowed the Priest’s window on replay. |
| `A201` | 1 | `SetPlacementMode` | `{A2:n}` | Window placement mode. Changing `1` to `0` moved the Priest’s window upward. The full mode behavior is only partly mapped. |
| `A401` | 1 | `SetSpeaker` | `{A4:id}` | Select the displayed portrait and speaker name. For example, `1314` is the Priest and `83` is Reese. See [faces.txt](../faces.txt). |
| `A500` | 0 | `WaitForActions` | `{A5}` | Suspend dialogue processing while queued scene actions remain. When inserted after `B504`, the message stayed hidden while Kramer moved. Without `A500`, the line continued typing over the movement. |
| `A601` | 1 | `SetPortraitMirror` | `{A6:n}` | Toggle horizontal mirroring of the portrait sprite using the argument’s low bit. `0` leaves the sprite in its original orientation and `1` requests the flip. Kramer faced the opposite direction with `1` on replay. The sprite routine ignores the flip for a fixed list of sprite IDs. |
| `A701` | 1 | `InsertIcon` | `{A7:id}` | Draw an inline icon in the guide renderer and advance by its width. The replay displayed all seven IDs in order. `0` Circle button, `1` Cross button, `2` star, `3` filled circle, `4` diamond, `5` Limited, `6` Rare. |
| `A801` | 1 | `OffsetTextX` | `{A8:x}` | Add a signed horizontal offset to the guide renderer’s current text position. `40` shifted the following text right in the callback test. |
| `A901` | 1 | `OffsetTextY` | `{A9:y}` | Add a signed vertical offset to the guide renderer’s current text position. `20` shifted the following text down in the callback test. |
| `AA01` | 1 | `CenterGuideText` | `{AA:n}` | Set the guide renderer’s line-centering flag. A nonzero value makes it offset the line by half the difference between the available width and measured text width. An early callback test showed the line starting farther right with `1`. |
| `AB01` | 1 | `SetRegisteredSpeaker` | `{AB:slot}` | Look up the actor ID registered in the given slot and use the same portrait and name routine as `A401`. In Arina's greeting, changing the resolved ID from `344` to `83` replaced her name and portrait with Reese's. |
| `AC01` | 1 | `SetTextInset` | `{AC:n}` | Set the text’s top inset. Changing `0` to `1` moved the text down about one line without moving the window. |
| `AD01` | 1 | `SetTypingDelay` | `{AD:n}` | Delay before text appears. Changing `40` to `600` left an already-open window blank visibly longer. The handler stores the value for the dialogue countdown. |
| `AE00` | 0 | `InsertReeseName` | `{AE}` | Insert Reese's name into the dialogue text. The handler at `0x00315860` gets actor ID `83` and formats the name lookup key `un083`. Replacing the currency suffix in Kramer's dialogue with `{AE}` displayed “My fee's 850Reese.” CLIBSTool displays this command as `▲`. |
| `AF01` | 1 | `HideWindowTail` | `{AF:n}` | Toggle the window-tail suppression flag. `1` removed the tail in Kramer’s dialogue and `0` kept it visible. |
| `B001` | 1 | `SetNameplateVisibility` | `{B0:n}` | Control the separate speaker nameplate in the renderer that reads this flag. `0` suppresses that draw call and a nonzero value allows it when the renderer’s other conditions are met. On replay, `0` hid Kramer’s and Valery’s nameplates and `1` showed them. |
| `B101` | 1 | `HideAdvanceIcon` | `{B1:n}` | Toggle the indicator drawn from `icon/page.ar` in both dialogue windows. `1` hid the red advance icon in Kramer’s dialogue. `0` showed it. |
| `B201` | 1 | `SetOverlapCheck` | `{B2:n}` | Set the two-window overlap flag. `0` skips the rectangle-overlap check, and a nonzero value enables it when actor-relative placement is active. The exact visual result can depend on the scene layout. |
| `B401` | 1 | `SetActorDirection` | `{B4:n}` | One-word form. The traced dialogue handler skips the town direction call when fewer than two argument words are available. Any separate behavior for this form is unverified. |
| `B402` | 2 | `SetActorDirection` | `{B4:id,dir}` | Change the facing direction of a town actor. The first word is an unsigned actor ID and the second a signed direction value. Verified by disassembly. The special-looking argument `9900` has no verified visual meaning. |
| `B504` | 4 | `MoveTownActor` | `{B5:actor,x,y,frames}` | Queue a town actor’s movement to the supplied coordinates over the requested duration. A nonpositive duration defaults to `20`. Kramer visibly moved when this command was inserted with his actor ID. |
| `B602` | 2 | `RegisterActorAnchor` | `{B6:actor,slot}` | Project the actor’s position to the screen and register it in a window anchor slot. Registering Reese in slot `0` moved Kramer’s bubble and pointer to Reese while retaining Kramer’s portrait and name. |
| `B701` | 1 | `InsertPrice` | `{B7:slot}` | Insert the registered number as decimal digits. In slot 7, changing register `0` from `850` to `1234` changed Kramer's displayed fee. The script supplies the following `D`. |
| `B800` | 0 | `ShowYesNo` | `{B8}` | Show a two-option Yes/No choice. The handler at `0x00315150` sets up two selectable entries containing the fixed strings “Yes” and “No”. Adding this command to Kramer's dialogue displayed those two choices inside the bubble. |
| `B901` | 1 | `InsertLiteralText` | `{B9:slot}` | Insert a string from the registered inline string buffer. The renderer at `0x00316380` reads one of five 65-byte strings starting at `0x0052D790`. Replacing Kramer's number command with `{B9:0}` and registering `TEST` displayed “My fee's TESTD.” The [original mercenary prompt](../Script/2435.msg.txt#L58) also uses slot `0`. Its registered text remains unverified in replay. |
| `BA01` | 1 | `SetWindowAnchor` | `{BA:slot}` | Anchor the window to a participant slot. Changing `0` to `1` moved the Priest’s window and pointer while keeping the portrait and name. |
| `BC01` | 1 | `InsertItemName` | `{BC:slot}` | Insert the name of the item registered in the given slot. The registration routine resolves `itNNN`. Registering item `1` and substituting `{BC:0}` for Kramer’s fee displayed “Dagger”. |
| `BD01` | 1 | `InsertRegisteredText` | `{BD:slot}` | Insert text from a registered text object. Arina's tavern greeting uses slot `0` for the name “Czene”. Skipping the handler removed the word from the sentence while leaving Arina's portrait and name visible. |

## Headers with unverified meanings

| Header | Parameter count | Uses | Evidence |
| --- | ---: | ---: | --- |
| `C001` | 1 | 3 | All three use `0`: `msg/evm0003.ar:0`, `msg/evm9999.ar:0`, and `msg/evm9999.ar:9999`. The first two have no text. The third contains only `。`. Inserting `{C0:0}` and `{C0:39168}` into Kramer’s dialogue yielded identical screenshots. Both dialogue handlers received the argument and took their default paths. The purpose in the original entries remains unverified. |
| `C101` | 1 | 17 | Starts six shop greetings in `msg/evm0003.ar` and eleven story entries in `msg/evm1984.ar`. In the story entries, arguments `1`–`6` match the final two digits of the entry ID. |

## How to recheck a command

1. Locate the message by archive and entry ID. Read the raw words and advance past the parameter count given by the header.
2. In the English v2.3 executable, follow the opcode from the dialogue dispatcher at `0x00313A70` or the render callback at `0x00314F50`. Trace where the handler’s writes are read. Guide text also uses its own callback at `0x0018EDF0`.
3. In PCSX2, replay a copy of a save made before the command runs. Change one argument at a time and compare the same point in the scene. For effects that have no visible marker, trace the handler and inspect the resulting state in RAM.
