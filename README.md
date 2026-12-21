# A copy of the United States Treasury's sanctions list

This repository holds an unchanged copy of the two files of the "Specially
Designated Nationals" list that the Office of Foreign Assets Control (OFAC)
publishes:

| File | What it is |
| --- | --- |
| `SDN.CSV` | One line per listed party |
| `SDN_COMMENTS.CSV` | The rest of any remark too long for the first file |
| `READ.json` | When the two files were last read from the publisher, and the SHA-256 of each |

A scheduled job reads both files from
`sanctionslistservice.ofac.treas.gov` every four hours and keeps them here.
Nothing in them is edited. A file that did not arrive whole is never kept:
the last good copy stays, and `READ.json` keeps its older time, so anyone
reading can tell how old the copy is.

## Why it exists

Some hosting networks cannot connect to the publisher's server. A service
running there can read the list from this copy instead, check each file
against the SHA-256 in `READ.json`, and refuse a copy that is too old.

## What it is not

This is **not an official source**. The official list is at
<https://sanctionslist.ofac.treas.gov>. For anything that matters, read it
there, or compare what you read here with it. The history of this repository
shows every change to the files and when it was read.

The files are a work of the United States government.
