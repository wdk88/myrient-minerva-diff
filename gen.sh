wget -nc https://myrient-listing-2026-03.d19pab99dmtdp1.amplifyapp.com/myrient.erista.me-files-listing.2026-03-17.warc.gz
wget -nc https://minerva-archive.org/assets/hashes.db

sqlite3 hashes.db "SELECT full_path FROM files;" | sort | uniq > files_minerva_from_db.txt

python3 <<EOF | sort | uniq > files_myrient_from_warc.txt
from warcio.archiveiterator import ArchiveIterator
import re
import urllib.parse

input_file = 'myrient.erista.me-files-listing.2026-03-17.warc.gz'

with open(input_file, 'rb') as stream:
  for record in ArchiveIterator(stream):
    if record.rec_type == 'response':
      url = record.rec_headers.get_header('WARC-Target-URI')
      if url and url.endswith('/'):
        content = record.content_stream().read().decode('utf-8', errors='ignore')
        for line in content.splitlines():
          if m := re.fullmatch(r'<tr><td class="link"><a href="([^"]+)" title="[^"]+">[^<]+</a></td><td class="size">([^<]+)</td><td class="date">([^<]+)</td></tr>', line):
            n, s, d = m.groups()
            n = urllib.parse.unquote(n).rstrip('/')
            if n == '.' or n == '..' or  s == '-':
              continue
            else:
              full_path = urllib.parse.unquote(url).replace('https://myrient.erista.me/files/', './') + n
              print(full_path)
EOF

diff files_myrient_from_warc.txt files_minerva_from_db.txt > diffs.txt
