"""
02_Remove_Duplicates.py

Usage:
    python 02_Remove_Duplicates.py "your input string here"
or
    Import remove_duplicates from the file and call it directly.

Function:
    remove_duplicates(s: str) -> str
    Removes duplicate characters preserving their first occurrence order,
    e.g. "banana" -> "ban"
"""

def remove_duplicates(s: str) -> str:
    """Remove duplicate characters while preserving order."""
    seen = set()
    result_chars = []
    for ch in s:
        if ch not in seen:
            seen.add(ch)
            result_chars.append(ch)
    return ''.join(result_chars)

def main():
    samples = ["banana", "mississippi", "aabbcc", "Hello, World!", ""]
    for s in samples:
        print(f'"{s}" -> "{remove_duplicates(s)}"')

if __name__ == '__main__':
    main()
