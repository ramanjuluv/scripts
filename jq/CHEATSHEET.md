# jq cheat sheet

`jq` parses JSON structurally. Quote filters with single quotes in Bash/Zsh;
PowerShell quoting can differ when invoking native programs.

```bash
jq '.' response.json
jq '.name' response.json
jq -r '.name' response.json             # raw string, without JSON quotes
jq '.items[]' response.json
jq '.items[] | .name' response.json
jq '.items[] | select(.enabled == true)' response.json
jq '.items | length' response.json
jq 'keys' response.json
jq 'map(.name)' response.json
jq 'sort_by(.createdAt) | reverse' response.json
jq '{id: .id, displayName: .name}' response.json
```

Pipelines and safe variables:

```bash
curl --silent --fail-with-body https://api.example.com/items | jq '.items[]'
jq --arg name "$NAME" '.items[] | select(.name == $name)' response.json
jq --argjson limit 10 '.items[:$limit]' response.json
jq -s 'add' one.json two.json            # slurp inputs into an array, then merge
jq -c '.items[]' response.json           # compact JSON, one item per line
jq -e '.healthy == true' health.json     # status code reflects truthy result
```

`jq` writes transformed JSON to standard output; it does not edit the input
file in place. Write to a temporary file, validate success, then replace the
original if an edit is intended.

Use `jq --help` and the official manual: <https://jqlang.org/manual/>.
