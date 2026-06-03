# Menu UX and Pause Behaviour

## Issue

Some users reported that after completing one menu action, pressing Enter to return to the menu worked, but the next selected number did not execute until the same number was entered again.

This is usually caused by console input handling around `Read-Host` and pause prompts in menu-driven PowerShell tools.

## Fix in v2.2

The toolkit now uses:

- `Console.ReadKey()` for the post-action pause
- Input buffer clearing after pause
- A dedicated `Read-MenuChoice` function
- Input trimming
- Blank input handling
- Numeric range validation

## Result

After completing a menu action:

1. Press Enter to return to the menu.
2. Type the next menu number.
3. The selected command runs immediately.

No double entry should be required.
