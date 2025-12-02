"""
01_Time_Converter.py

Usage:
    python 01_Time_Converter.py 130
or
    Import the function convert_minutes from the file and use it in your code.

Function:
    convert_minutes(minutes: int) -> str
    Returns a string like "2 hrs 10 minutes" or "0 hrs 5 minutes".
"""

def convert_minutes(total_minutes: int) -> str:
    """Convert minutes (int) into 'X hrs Y minutes' string."""
    if total_minutes < 0:
        raise ValueError("minutes must be non-negative")
    hours = total_minutes // 60
    minutes = total_minutes % 60
    hrs_label = "hr" if hours == 1 else "hrs"
    mins_label = "minute" if minutes == 1 else "minutes"
    return f"{hours} {hrs_label} {minutes} {mins_label}"

def main():
    # sample inputs for demonstration
    samples = [130, 45, 60, 0, 15]
    for m in samples:
        print(f"{m} minutes -> {convert_minutes(m)}")


if __name__ == '__main__':
    main()
