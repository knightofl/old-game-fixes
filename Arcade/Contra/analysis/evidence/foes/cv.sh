python3 -I tools/coverage.py main -v | awk '/^[0-9A-F][0-9A-F][0-9A-F][0-9A-F] /{ if ($1>="9FB1" && $1<="BE4F") print } /executed/'
