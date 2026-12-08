---
name: development
model: Lmlm
title: AppleScript
version: 0.2.1
description:  An AppleScript automation project designed to organize, process, archive, and report on local files in macOS.
author: Seriki Walter Yakub
language: AppleScript
platform: macOS
---

does:

* Create and manage local directories.
* Organize downloaded PDF and image files.
* Merge PDF documents using pdfunite.
* Archive images using ZIP.
* Generate execution reports.
* Demonstrate AppleScript handlers and script-object inheritance.
* Provide reusable AppleScript modules and tests.

accessibility:
filesystem: Local Downloads directory
applications:
- Finder
- System Events (where required)
shell_commands:
- pdfunite
- zip
- tr
- mv
permissions:
- Filesystem access
- Automation permission for Finder
- Script execution permission

requirements:

* macOS
* AppleScript
* Poppler (for pdfunite)
* System ZIP utility

outputs:

* PDFs/
* Images/
* PDFs/merged.pdf
* Images/images.zip
* Lmlm_Report.txt

safety:

* Operates on local files.
* Avoids overwriting existing files.
* Reports processing failures.
* Requires user authorization for applicable automation permissions.

status: development
The metadata describes the Lmlm AppleScript development project. I would formalize it as a project manifest and keep the Google Home SYNC documentation separate because it describes a different integration.

1. Project manifest

⸻

name: development
model: Lmlm
title: AppleScript
version: 0.2.0
description: >
An AppleScript automation project designed to organize,
process, archive, and report on local files in macOS.
author: Seriki Walter Yakub
language: AppleScript
platform: macOS

does:

* Create and manage local directories.
* Organize downloaded PDF and image files.
* Merge PDF documents using pdfunite.
* Archive images using ZIP.
* Generate execution reports.
* Demonstrate AppleScript handlers and script-object inheritance.
* Provide reusable AppleScript modules and tests.

accessibility:
filesystem: Local Downloads directory
applications:
- Finder
- System Events (where required)
shell_commands:
- pdfunite
- zip
- tr
- mv
permissions:
- Filesystem access
- Automation permission for Finder
- Script execution permission

requirements:

* macOS
* AppleScript
* Poppler (for pdfunite)
* System ZIP utility

outputs:

* PDFs/
* Images/
* PDFs/merged.pdf
* Images/images.zip
* Lmlm_Report.txt

safety:

* Operates on local files.
* Avoids overwriting existing files.
* Reports processing failures.
* Requires user authorization for applicable automation permissions.

status: development

2. Functional scope

Lmlm AppleScript — functional components

File organization

Defined

PDF processing

Defined

Image compression

Defined

Report generation

Defined

Runtime testing

Pending verification

3. Separate documentation: Google Home SYNC

The five Google Home device types belong in a separate integration specification:

Device	Google Home trait
Thermostat	TemperatureSetting
Lock	LockUnlock
Camera	CameraStream
Speaker	Volume, MediaState
Switch	OnOff

This is a separate cloud-device integration, not functionality implemented by the local Downloads organizer.

Architecture recommendation: Keep AppleScript file automation in Lmlm.AppleScript and Google Home device synchronization in its own integration module. Do not imply that the AppleScript project currently implements Google Home SYNC.
