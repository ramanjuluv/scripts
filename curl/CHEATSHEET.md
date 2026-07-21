# curl cheat sheet

Quote URLs containing `?`, `&`, or shell metacharacters. Use `curl.exe` in
Windows PowerShell 5.1 when you specifically want the executable rather than
its historical `curl` alias.

```bash
curl https://example.com
curl --head https://example.com
curl --include https://example.com
curl --verbose https://example.com
curl --fail-with-body https://example.com/api
curl --location https://example.com/redirect
curl --output file.zip https://example.com/file.zip
curl --remote-name https://example.com/file.zip
curl --continue-at - --output file.zip https://example.com/file.zip
```

HTTP requests:

```bash
curl --request GET 'https://api.example.com/items?limit=10'
curl --header 'Accept: application/json' https://api.example.com/items
curl --json '{"name":"demo"}' https://api.example.com/items
curl --data-urlencode 'q=hello world' https://example.com/search
curl --form 'file=@report.txt' https://example.com/upload
curl --write-out '%{http_code}\n' --output /dev/null --silent https://example.com
```

Use environment variables or the service’s credential mechanism rather than
committing tokens. Be aware that command arguments can appear in history and
process listings. Do not use `--insecure` as a routine workaround; it disables
TLS certificate verification.

```bash
curl --config request.conf
curl --help all
```

Official documentation: <https://curl.se/docs/>.
