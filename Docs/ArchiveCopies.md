# Archive copies

The Japanese ISO contains 17 byte-identical pairs of nested archives and top-level DATA3 resources. Some pairs differ in the English ISO. `Unpack` extracts and exports the nested originals. Make translation and image edits under the original paths in `Script` and `Pictures`.

When an original was packed in the current or an earlier run, `Pack` writes its on-disk bytes directly to the copy's resource ID. For originals that have never been packed, the copy keeps its bytes from the input ISO.

| Top-level copy ID | Original archive under `cDATA3` |
| --- | --- |
| `549` | `14/sysfont.ar` |
| `552` | `14/namene.ar` |
| `2261` | `13/mission.ar` |
| `2283` | `14/guidemsg.ar` |
| `2412` | `8/evm0320.ar` |
| `2435` | `14/evm0050.ar` |
| `2449` | `13/evitem.ar` |
| `2455` | `4/athmap06.ar` |
| `2456` | `0/athmap05.ar` |
| `2457` | `1/athmap04.ar` |
| `2458` | `6/athmap03.ar` |
| `2459` | `11/athmap02.ar` |
| `2460` | `2/athmap01.ar` |
| `2931` | `13/qlistwp.ar` |
| `2932` | `13/qitemwp.ar` |
| `2939` | `13/misswp2.ar` |
| `2940` | `13/misswp.ar` |
