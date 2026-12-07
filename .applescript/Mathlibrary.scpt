
-- MathLibrary.scpt
-- Reusable library of mathematical handlers

use AppleScript version "2.4"

on areaOfCircle from radius
    if class of radius is not in {real, integer} then
        error "Radius must be a number."
    end if

    if radius < 0 then
        error "Radius cannot be negative."
    end if

    return radius * radius * pi
end areaOfCircle

on factorial(x)
    if class of x is not integer then
        error "Factorial requires an integer."
    end if

    if x < 0 then
        error "Factorial is undefined for negative integers."
    end if

    set resultValue to 1

    repeat with i from 2 to x
        set resultValue to resultValue * i
    end repeat

    return resultValue
end factorial

on square(x)
    return x * x
end square

on cube(x)
    return x * x * x
end cube
