import math
import sys


def capacity(free_gib):
    if not math.isfinite(free_gib) or free_gib < 0:
        raise ValueError("expected finite nonnegative capacity")
    return "pause" if free_gib < 15 else "ready"


if __name__ == "__main__":
    print(capacity(float(sys.argv[1])))
