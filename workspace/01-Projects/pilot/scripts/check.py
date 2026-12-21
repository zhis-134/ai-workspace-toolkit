import subprocess
import sys
from pathlib import Path

subprocess.run([sys.executable, "-B", "-m", "unittest", "discover", "-s", "tests", "-v"],
               cwd=Path(__file__).resolve().parents[1], check=True)
