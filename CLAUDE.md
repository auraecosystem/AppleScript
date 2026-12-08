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
