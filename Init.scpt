use AppleScript version "2.4"
use scripting additions

(*
    Init.scpt
    Entry point for the repository's modular AppleScript examples.

    The existing .applescript/Mathlibrary.scpt is AppleScript source text
    despite its .scpt suffix. Compile it to a temporary compiled script before
    loading it; do not overwrite the tracked source file.
*)

property runtimeName : "LMLM AppleScript Runtime"
property runtimeVersion : "0.1.0"

on compileAndLoadLibrary(sourcePOSIXPath)
    set temporaryDirectory to missing value
    try
        set temporaryDirectory to do shell script "mktemp -d"
        set compiledPOSIXPath to temporaryDirectory & "/Mathlibrary.compiled.scpt"

        do shell script "osacompile -o " & quoted form of compiledPOSIXPath & " " & quoted form of sourcePOSIXPath

        set libraryObject to load script (POSIX file compiledPOSIXPath)

        -- The loaded script object remains available in memory after its
        -- compiled temporary file is removed.
        do shell script "rm -rf " & quoted form of temporaryDirectory
        return libraryObject
    on error errorMessage number errorNumber
        if temporaryDirectory is not missing value then
            try
                do shell script "rm -rf " & quoted form of temporaryDirectory
            end try
        end if
        error "Could not compile/load library: " & errorMessage number errorNumber
    end try
end compileAndLoadLibrary

on run
    try
        set projectRoot to do shell script "dirname " & quoted form of (POSIX path of (path to me))
        set mathSourcePath to projectRoot & "/.applescript/Mathlibrary.scpt"

        set mathLibrary to my compileAndLoadLibrary(mathSourcePath)

        -- Explicit exports: AppleScript does not expose general handler
        -- reflection, so supported calls are intentionally enumerated here.
        set circleArea to mathLibrary's areaOfCircle from 5
        set factorialResult to mathLibrary's factorial(5)
        set squareResult to mathLibrary's square(5)
        set cubeResult to mathLibrary's cube(5)

        if factorialResult is not 120 then error "MathLibrary smoke test failed: factorial(5)."
        if squareResult is not 25 then error "MathLibrary smoke test failed: square(5)."
        if cubeResult is not 125 then error "MathLibrary smoke test failed: cube(5)."

        return {runtimeName:runtimeName, version:runtimeVersion, status:"initialized", library:"MathLibrary", results:{circleArea, factorialResult, squareResult, cubeResult}}
    on error errorMessage number errorNumber
        error "Runtime initialization failed: " & errorMessage number errorNumber
    end try
end run
