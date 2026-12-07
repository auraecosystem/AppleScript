# Aura Ecosystem — AppleScript

This repository contains AppleScript automation experiments and the legacy **appledoc** Objective-C documentation tool. The repository's active default branch is `main`; `master` is retained as a historical line. The old README statement directing users to `master` is no longer applicable.

## LMLM Downloads automation

`Lmlm.applescript` organizes files in the current user's Downloads folder:

- Moves top-level PDF files into `Downloads/PDFs`.
- Moves top-level JPG, JPEG, and PNG files into `Downloads/Images`.
- Merges all eligible PDFs in the PDF folder into `merged.pdf` when there are at least two source PDFs.
- Archives eligible images into `images.zip`.
- Writes a fresh `Lmlm_Report.txt` report in Downloads.

The generated `merged.pdf` and `images.zip` are excluded from their own input sets on subsequent runs. Input paths are quoted before shell commands are invoked, and source paths are processed in deterministic lexical order. Failed moves or archive operations are recorded in the report.

### Run

Preview the planned operation without creating folders, moving files, creating archives, or writing the report:

```sh
osascript Lmlm.applescript --dry-run
```

Execute the automation with an interactive confirmation prompt:

```sh
osascript Lmlm.applescript
```

After reviewing the preview, automation can be run without the prompt using:

```sh
osascript Lmlm.applescript --yes
```

### Dependencies

- macOS with AppleScript and Finder.
- `pdfunite` (from Poppler) when two or more PDFs are available to merge.
- `zip` for image archiving; the standard macOS command-line environment normally provides it.

The script does not install dependencies. If a required command is missing, that operation fails visibly and the error is included in the report. Review the dry-run output before execution: execution moves matching files out of the Downloads root.

## Legacy AppleDoc project

The `appledoc/` source tree and `appledoc.xcodeproj` are retained as a separate legacy Objective-C documentation subsystem. They are not the LMLM automation runtime. The legacy project currently uses an older Swift/Xcode configuration; the modern automation workflow validates AppleScript compilation and does not claim that the legacy AppleDoc application builds successfully.

See the repository's [Style Guide](documents/Style%20Guide.md) and [Contribution Guide](documents/Contribution%20Guide.md).

## License

The legacy AppleDoc source retains its original Gentle Bytes BSD-style license notice below. Preserve that notice in redistributions of the covered source.

Copyright (c) 2009-2015, Gentle Bytes
All rights reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
