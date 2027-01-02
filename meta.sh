#!/bin/bash

set -Eeo pipefail
on_err() {
  local exit_code=$?
  local line_no=${BASH_LINENO[0]}
  local source_file=${BASH_SOURCE[1]}
  echo "Error in ${source_file}, line ${line_no} (exit code: ${exit_code})."
}
trap on_err ERR

dbfile="$1"
buildtag="$2"
echo "file $dbfile"
echo "tag $buildtag"
ft=`stat -c %Y "${dbfile}"`
fz=`stat -c %s "${dbfile}"`
if [ -e "${buildtag}" -a ! -d "${buildtag}" ]; then
	build=$(cat "${buildtag}")
else
	build="${buildtag}"
fi
build="${build//\'/\'\'}"
#echo "size ${fz}"
#echo "build <${build}>"

sqlite3 ${dbfile} << EOF
CREATE TABLE IF NOT EXISTS meta (created INTEGER, dbsize INTEGER, build TEXT);
DELETE FROM meta;
INSERT INTO meta (created,dbsize,build) VALUES (CURRENT_TIMESTAMP,${fz},'${build}');
EOF

sqlite3 ${dbfile} << EOF
SELECT created, dbsize, SUBSTR(build,INSTR('${build}','Date'),39) FROM meta;
EOF
