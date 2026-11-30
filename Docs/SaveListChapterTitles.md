# Save-list chapter title abbreviations

Investigation date: 2026-11-16.

## Problem

Long English main-mission titles overlap the turn/time column or extend beyond the save-list panel. This occurs in the saved-games preview on the system-file selection screen and in the save selection screen inside a profile.

The observed examples include `13Ch. Main: Silent City` and `11Ch. Main: Bloodstained Valley`. Side-mission rows such as `12Ch. Side: Here...` already use an abbreviated title.

## How the existing ellipsis works

The visible ellipsis is literal text in a separate abbreviated resource entry. The traced save-list selection paths do not calculate an abbreviation from the rendered title width or enable ellipsis through a flag.

The entries are present in `Script/14/sysfont.ar.txt`, with corresponding entries in `Script/549.msg.txt`:

| Resource key | Text | Role |
| --- | --- | --- |
| `quest084` | `The Heretic God` | Full side-mission title |
| `quest_s084` | `Here...` | Abbreviated side-mission title |
| `mission011` | `Bloodstained Valley` | Main-mission title |
| `mission013` | `Silent City` | Main-mission title |

Other side missions follow the same convention, for example `quest002 = Looters` and `quest_s002 = Loot...`. No `mission_s` entries were found in `Script/14/sysfont.ar.txt`.

## Executable findings

The investigation used `Utils/MipsInspect.cjs` to inspect `BinaryTexts/Source/SLPS_254.97` and compared the relevant instruction words with the current root-level `SLPS_254.97`. The instructions listed below are identical in both files.

All offsets below are hexadecimal **file offsets**, not runtime addresses. For this executable, the relevant runtime addresses equal file offsets plus `0x000FFF00`.

The save-list code selects a title prefix and a numeric ID. Main missions use `mission`; side missions use `quest_s`. With three-digit IDs, these resolve to resource names such as `mission011` and `quest_s084`.

| String file offset | Runtime address | String |
| --- | --- | --- |
| `0x003B0B30` | `0x004B0A30` | `mission` |
| `0x003B0B38` | `0x004B0A38` | `%s%03d` |
| `0x003B0BA0` | `0x004B0AA0` | `quest_s` |

Two selection paths use these prefixes:

| Path | Main-mission prefix instructions | Side-mission prefix instructions |
| --- | --- | --- |
| Function beginning at `0x0023CB80` | `0x0023CC38`: `lui v1, 0x004B`; `0x0023CC40`: `addiu v1, v1, 0x0A30` | `0x0023CC90`: `lui v1, 0x004B`; `0x0023CC98`: `addiu v1, v1, 0x0AA0` |
| Second list path | `0x0023D060`: `lui t0, 0x004B`; `0x0023D06C`: `addiu t0, t0, 0x0A30` | `0x0023D090`: `lui t0, 0x004B`; `0x0023D098`: `addiu t0, t0, 0x0AA0` |

These findings explain why side-mission titles have ellipses while long main-mission titles overflow: the side-mission list selects a separate short resource, whereas the main-mission list selects the full title.

## Short title design

Extend the existing resource convention to main missions:

1. Add separate abbreviated entries such as `mission_s011` and `mission_s013`.
2. Store a null-terminated `mission_s` prefix in suitable executable storage and redirect both main-mission list paths to it.
3. Keep the existing `missionNNN` resources for full titles.
4. Choose abbreviations using the available rendered width, including the chapter/type prefix and space reserved for the turn/time column.

For example, `mission_s011 = Blood...` illustrates the mechanism; the final wording and fit have not been tested.

The new `mission_s` string requires 10 bytes including its terminator. The existing `mission` string occupies 8 bytes including its terminator and is immediately followed by `%s%03d`, so it must not simply be overwritten in place.

Shortening `mission011` directly is not a list-specific fix: it can affect other consumers of the full title. Separate short entries allow the list to be abbreviated while retaining full titles elsewhere.

## TARC filename hashes

Each TARC entry is three little-endian 32-bit words: the encoded payload offset, the stored payload size, and a 27-bit hash of the filename bytes. The hash depends only on the filename, so a new entry with the same name has the same hash in `549` and `14/sysfont.ar`.

The hash routine starts at ELF file offset `0x0001C200`. For up to four bytes, it packs the bytes in big-endian order. For longer names, it starts with the byte length, XORs each byte shifted left by eight, and performs eight rounds of shifting left by one and XORing `0x1201` when bit 26 of the shifted word is set. It returns the low 27 bits. The filename's null terminator is excluded.

```csharp
static uint TarcNameHash(ReadOnlySpan<byte> name)
{
    uint hash = 0;
    if (name.Length <= 4)
    {
        foreach (byte b in name)
            hash = (hash << 8) | b;
    }
    else
    {
        hash = (uint)name.Length;
        foreach (byte b in name)
        {
            hash ^= (uint)b << 8;
            for (int bit = 0; bit < 8; bit++)
            {
                hash <<= 1;
                if ((hash & 0x04000000u) != 0)
                    hash ^= 0x1201u;
            }
        }
    }

    return hash & 0x07FFFFFFu;
}
```

The lookup at ELF file offsets `0x00000674–0x000006DC` calls the hash routine, reads the archive count at header offset `+4`, and scans 12-byte entries starting at `+16`. It compares the word at entry offset `+8` and stops on the first match, so new entries can be appended in existing table order. Reject a new hash that duplicates another entry in the same archive.

The routine reproduced all 35,621 entries across 477 local TARC archives in `pDATA3`, `cDATA3`, and `lDATA3`. All 15 proposed `mission_sNNN` hashes are distinct and none conflicts with an existing entry in `pDATA3/549` or `cDATA3/14/sysfont.ar`. Example hashes are `mission_s001 = 0x006D043C`, `mission_s011 = 0x016D043C`, and `mission_s013 = 0x016F043C`.

## Migration and packing workflow

### Candidate prefix storage checked on 2026-11-27

The padding highlighted in the hex editor provides a candidate location:

- The date/time format at `0x003B0BD0` ends with its null terminator at `0x003B0BF3`.
- `0x003B0BF4` through `0x003B0BFF` contains 12 zero bytes in both the source and current executable.
- The next string, the play-time format, begins at `0x003B0C00`.
- `mission_s\0` fits at `0x003B0BF4` through `0x003B0BFD`, leaving two zero bytes before the next string and preserving the preceding terminator.

The candidate runtime address is `0x004B0AF4`. An aligned 32-bit pointer scan and a scan of `lui` followed within 64 bytes by matching-register `addiu`/`ori` address construction in the first `0x00300000` bytes found no references into runtime addresses `0x004B0AF4–0x004B0AFF`. These static checks do not prove absence of indirect accesses or runtime writes.

With this location, the existing `lui` instructions can remain unchanged. The proposed writes are:

| File offset | Original | Proposed |
| --- | --- | --- |
| `0x003B0BF4` | Ten zero bytes | `6D 69 73 73 69 6F 6E 5F 73 00` (`mission_s\0`) |
| `0x0023CC40` | Word `0x24630A30` | Word `0x24630AF4` (`addiu v1, v1, 0x0AF4`) |
| `0x0023D06C` | Word `0x25080A30` | Word `0x25080AF4` (`addiu t0, t0, 0x0AF4`) |

Instruction words are stored little-endian. Only the low byte of each instruction differs for this address (`30` becomes `F4`). The migration applies these writes to the working ELF and preserves the original `mission` prefix.

`ShortChapterName` runs after unpack and before pack. It grows each archive from 4,168 to 4,183 entries and seeds the new entries with copies of the full-title payloads. It checks the expected names and hashes when the archive already has 4,183 entries. Migrating an archive marks its script pending so the next pack generates the initial short titles.

### Archive alignment

The 15 new table rows take 180 bytes. The first implementation moved all existing payloads by 180 bytes, which kept their offsets divisible by four and changed their alignment within larger boundaries. In both archives, `font.ttx` moved from `50,032` to `50,212`. An English comparison ISO reproduced the broken glyphs with the stock font bytes. An otherwise identical test restored the original placement modulo 64 and the glyphs rendered correctly.

The migration now inserts 12 bytes of padding after the enlarged table, so existing payloads move by 192 bytes. It also repairs already migrated archives with the old layout. Repacking preserves each entry's offset modulo 64 in `549`, `sysfont.ar`, and its containing archive `14`, including when the new `sysfont.ar` grows. This keeps the stock alignment of existing payloads without requiring every entry to start on a 64-byte boundary.

During pack, the tool regenerates titles only for an affected `549` or `sysfont.ar`. It reads the full titles after script import and measures glyph advances from the applied 549 font. The estimated budget is 70 pixels including any ellipsis. The tool queues the generated loose files for that pack and writes the corresponding sections to the normal scripts with `# Do not edit. Generated automatically.` Script export follows the archive contents, so unpacking a patched ISO exports the short titles without that comment.

An isolated unpack and pack verified the 30 entries, hashes, payloads, and ELF bytes in the packed ISO. An unchanged pack skipped generation. Editing only the 549 script regenerated just its titles, and a misspelled entry failed packing. Unpacking the resulting ISO exported both sets of short titles without the generated comment.

In-game verification should cover both save lists, long main-mission titles with turn counters and completed saves, unchanged side-mission abbreviations, and full titles in the detail panel. Adjust the 70-pixel estimate if the rendered titles approach the turn or time column too closely.
