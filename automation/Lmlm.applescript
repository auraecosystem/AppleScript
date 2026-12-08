-- LMLM Downloads automation
-- Organizes top-level Downloads files, merges every eligible PDF, archives images,
-- and writes a fresh operation report. Pass --dry-run to preview without changes.

on run argv
    set dryRun to false
    set skipConfirmation to false
    repeat with argumentValue in argv
        if (argumentValue as text) is "--dry-run" then
            set dryRun to true
        else if (argumentValue as text) is "--yes" then
            set skipConfirmation to true
        else
            error "Unknown argument: " & (argumentValue as text) & ". Supported arguments: --dry-run, --yes." number 64
        end if
    end repeat

    if not dryRun and not skipConfirmation then
        display dialog "LMLM will move matching files from Downloads into PDFs and Images, then create or replace the generated output files. Review with --dry-run first." with title "LMLM Downloads Automation" buttons {"Cancel", "Continue"} default button "Continue" cancel button "Cancel"
    end if

    set downloadsAlias to (path to downloads folder)
    set downloadsPOSIX to POSIX path of downloadsAlias
    set pdfFolderPOSIX to downloadsPOSIX & "PDFs/"
    set imageFolderPOSIX to downloadsPOSIX & "Images/"
    set reportPOSIX to downloadsPOSIX & "Lmlm_Report.txt"
    set movedPDFNames to {}
    set movedImageNames to {}
    set operationErrors to {}

    tell application "Finder"
        if not dryRun then
            if not (exists folder "PDFs" of downloadsAlias) then
                make new folder at downloadsAlias with properties {name:"PDFs"}
            end if
            if not (exists folder "Images" of downloadsAlias) then
                make new folder at downloadsAlias with properties {name:"Images"}
            end if
        end if
        set downloadFiles to every file of downloadsAlias
        set existingPDFFiles to {}
        set existingImageFiles to {}
        if dryRun then
            if exists folder "PDFs" of downloadsAlias then
                set existingPDFFiles to every file of (folder "PDFs" of downloadsAlias)
            end if
            if exists folder "Images" of downloadsAlias then
                set existingImageFiles to every file of (folder "Images" of downloadsAlias)
            end if
        end if
    end tell

    -- Move only matching top-level files. Generated outputs are not top-level inputs.
    repeat with sourceFile in downloadFiles
        tell application "Finder" to set sourceName to name of sourceFile
        if my hasExtension(sourceName, ".pdf") then
            if dryRun then
                set end of movedPDFNames to sourceName
            else
                try
                    tell application "Finder" to move sourceFile to (folder "PDFs" of downloadsAlias)
                    set end of movedPDFNames to sourceName
                on error errorMessage number errorNumber
                    set end of operationErrors to "Could not move " & sourceName & ": " & errorMessage & " (" & errorNumber & ")"
                end try
            end if
        else if my hasExtension(sourceName, ".jpg") or my hasExtension(sourceName, ".jpeg") or my hasExtension(sourceName, ".png") then
            if dryRun then
                set end of movedImageNames to sourceName
            else
                try
                    tell application "Finder" to move sourceFile to (folder "Images" of downloadsAlias)
                    set end of movedImageNames to sourceName
                on error errorMessage number errorNumber
                    set end of operationErrors to "Could not move " & sourceName & ": " & errorMessage & " (" & errorNumber & ")"
                end try
            end if
        end if
    end repeat

    set pdfSourcePaths to {}
    set imageSourcePaths to {}

    if dryRun then
        -- A preview includes files that would be moved, but never performs filesystem writes.
        repeat with sourceName in movedPDFNames
            set end of pdfSourcePaths to pdfFolderPOSIX & (sourceName as text)
        end repeat
        repeat with sourceName in movedImageNames
            set end of imageSourcePaths to imageFolderPOSIX & (sourceName as text)
        end repeat
        repeat with currentFile in existingPDFFiles
            tell application "Finder" to set currentName to name of currentFile
            if my hasExtension(currentName, ".pdf") and not my isMergedOutput(currentName) then
                set end of pdfSourcePaths to POSIX path of (currentFile as alias)
            end if
        end repeat
        repeat with currentFile in existingImageFiles
            tell application "Finder" to set currentName to name of currentFile
            if (my hasExtension(currentName, ".jpg") or my hasExtension(currentName, ".jpeg") or my hasExtension(currentName, ".png")) and not my isImageArchive(currentName) then
                set end of imageSourcePaths to POSIX path of (currentFile as alias)
            end if
        end repeat
    else
        tell application "Finder"
            set pdfFolderFiles to every file of (folder "PDFs" of downloadsAlias)
            set imageFolderFiles to every file of (folder "Images" of downloadsAlias)
        end tell

        repeat with currentFile in pdfFolderFiles
            tell application "Finder" to set currentName to name of currentFile
            if my hasExtension(currentName, ".pdf") and not my isMergedOutput(currentName) then
                set end of pdfSourcePaths to POSIX path of (currentFile as alias)
            end if
        end repeat

        repeat with currentFile in imageFolderFiles
            tell application "Finder" to set currentName to name of currentFile
            if (my hasExtension(currentName, ".jpg") or my hasExtension(currentName, ".jpeg") or my hasExtension(currentName, ".png")) and not my isImageArchive(currentName) then
                set end of imageSourcePaths to POSIX path of (currentFile as alias)
            end if
        end repeat
    end if

    set pdfSourcePaths to my sortTextList(pdfSourcePaths)
    set imageSourcePaths to my sortTextList(imageSourcePaths)
    set pdfCount to count of pdfSourcePaths
    set imageCount to count of imageSourcePaths
    set pdfResult to "No PDF merge required."
    set imageResult to "No image archive required."

    if pdfCount > 1 then
        if dryRun then
            set pdfResult to "DRY RUN: would merge " & pdfCount & " PDFs into merged.pdf."
        else
            set temporaryDirectory to ""
            try
                set temporaryDirectory to do shell script "mktemp -d " & quoted form of (pdfFolderPOSIX & ".lmlm-merge.XXXXXX")
                set temporaryOutput to temporaryDirectory & "/merged.pdf"
                set mergeCommand to "export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin; command -v pdfunite >/dev/null 2>&1 || { echo 'Required dependency not found: pdfunite (Poppler).' >&2; exit 127; }; pdfunite"
                repeat with sourcePath in pdfSourcePaths
                    set mergeCommand to mergeCommand & " " & quoted form of (sourcePath as text)
                end repeat
                set mergeCommand to mergeCommand & " " & quoted form of temporaryOutput
                do shell script mergeCommand
                do shell script "mv -f " & quoted form of temporaryOutput & " " & quoted form of (pdfFolderPOSIX & "merged.pdf")
                set pdfResult to "Merged " & pdfCount & " PDFs into merged.pdf."
            on error errorMessage number errorNumber
                set pdfResult to "PDF merge failed: " & errorMessage & " (" & errorNumber & ")"
                set end of operationErrors to pdfResult
            end try
            if temporaryDirectory is not "" then
                try
                    do shell script "rm -rf " & quoted form of temporaryDirectory
                end try
            end if
        end if
    else if pdfCount is 1 then
        set pdfResult to "One PDF found; no merge performed."
    end if

    if imageCount > 0 then
        if dryRun then
            set imageResult to "DRY RUN: would archive " & imageCount & " images into images.zip."
        else
            set temporaryDirectory to ""
            try
                set temporaryDirectory to do shell script "mktemp -d " & quoted form of (imageFolderPOSIX & ".lmlm-archive.XXXXXX")
                set temporaryOutput to temporaryDirectory & "/images.zip"
                set archiveCommand to "export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin; command -v zip >/dev/null 2>&1 || { echo 'Required dependency not found: zip.' >&2; exit 127; }; zip -q -j " & quoted form of temporaryOutput
                repeat with sourcePath in imageSourcePaths
                    set archiveCommand to archiveCommand & " " & quoted form of (sourcePath as text)
                end repeat
                do shell script archiveCommand
                do shell script "mv -f " & quoted form of temporaryOutput & " " & quoted form of (imageFolderPOSIX & "images.zip")
                set imageResult to "Archived " & imageCount & " images into images.zip."
            on error errorMessage number errorNumber
                set imageResult to "Image archive failed: " & errorMessage & " (" & errorNumber & ")"
                set end of operationErrors to imageResult
            end try
            if temporaryDirectory is not "" then
                try
                    do shell script "rm -rf " & quoted form of temporaryDirectory
                end try
            end if
        end if
    end if

    if dryRun then
        set modeLabel to "DRY RUN (no changes made)"
    else
        set modeLabel to "EXECUTION"
    end if
    set reportLines to {"LMLM Downloads Report", "Mode: " & modeLabel, "PDF files moved in this run: " & (count of movedPDFNames), "Image files moved in this run: " & (count of movedImageNames), pdfResult, imageResult, "Completed: " & (current date)}
    if (count of operationErrors) > 0 then
        set reportLines to reportLines & {"", "Errors:"} & operationErrors
    else
        set reportLines to reportLines & {"Errors: none"}
    end if
    set reportText to my joinText(reportLines)

    if not dryRun then
        try
            set reportFile to open for access (POSIX file reportPOSIX) with write permission
            set eof of reportFile to 0
            write reportText to reportFile
            close access reportFile
        on error errorMessage number errorNumber
            try
                close access reportFile
            end try
            error ("Could not write report: " & errorMessage) number errorNumber
        end try
    end if

    return reportText
end run

on hasExtension(fileName, extensionText)
    ignoring case
        if fileName ends with extensionText then return true
    end ignoring
    return false
end hasExtension

on isMergedOutput(fileName)
    ignoring case
        if fileName is "merged.pdf" then return true
    end ignoring
    return false
end isMergedOutput

on isImageArchive(fileName)
    ignoring case
        if fileName is "images.zip" then return true
    end ignoring
    return false
end isImageArchive

on sortTextList(inputList)
    set sortedList to inputList
    set itemCount to count of sortedList
    repeat with i from 1 to itemCount
        repeat with j from (i + 1) to itemCount
            if (item j of sortedList) comes before (item i of sortedList) then
                set temporaryItem to item i of sortedList
                set item i of sortedList to item j of sortedList
                set item j of sortedList to temporaryItem
            end if
        end repeat
    end repeat
    return sortedList
end sortTextList

on joinText(inputList)
    set previousDelimiters to AppleScript's text item delimiters
    set AppleScript's text item delimiters to return
    set outputText to inputList as text
    set AppleScript's text item delimiters to previousDelimiters
    return outputText
end joinText
