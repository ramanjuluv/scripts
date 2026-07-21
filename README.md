\# Scripts Workflow



This repository contains my personal workflow scripts for \*\*PowerShell (Windows)\*\* and \*\*Bash (WSL/Linux)\*\*.  

The goal is to keep a consistent environment across all machines (laptop, desktop, office) with minimal setup.



\---



\## 📂 Structure



```

scripts/

├── ps/        # PowerShell scripts (.ps1)

│   ├── devsetup.ps1

│   └── docker-start.ps1

└── bash/      # Bash/WSL scripts (.sh)

&#x20;   ├── devsetup.sh

&#x20;   └── docker-start.sh

```



\---



\## ⚡ Usage



\### PowerShell

1\. Add `D:\\scripts` to your \*\*PATH\*\*:

&#x20;  ```powershell

&#x20;  \[System.Environment]::SetEnvironmentVariable(

&#x20;      "Path", $env:Path + ";D:\\scripts", "User"

&#x20;  )

&#x20;  ```

2\. Run scripts directly:

&#x20;  ```powershell

&#x20;  ps\\devsetup.ps1

&#x20;  ```



\### Bash / WSL

1\. Add `/mnt/d/scripts` to your PATH in `\~/.bashrc`:

&#x20;  ```bash

&#x20;  export PATH=$PATH:/mnt/d/scripts

&#x20;  ```

2\. Run scripts directly:

&#x20;  ```bash

&#x20;  bash/devsetup.sh

&#x20;  ```



\---



\## 🛠️ Workflow Discipline



\- \*\*Profiles\*\* → keep small aliases/functions (`edge`, `chrome`, `ni`, `touch`).  

\- \*\*Scripts\*\* → keep complex workflows (multi‑app launchers, dev environment setup).  

\- \*\*Git repo\*\* → version control for scripts; clone/pull on personal machines, copy/paste essentials on office machines.



\---



\## ✅ Getting Started



1\. Create folders `ps/` and `bash/` inside `D:\\scripts`.  

2\. Add your first script (e.g., `devsetup.ps1`).  

3\. Commit changes:

&#x20;  ```powershell

&#x20;  git add .

&#x20;  git commit -m "Initial workflow setup"

&#x20;  ```

4\. Push to your remote repo (optional for personal machines).



\---



\## 🔑 Notes



\- Drive labels: \*\*Windows, Apps, Work, Data\*\*  

\- WSL mounts by drive letter (`/mnt/d`, `/mnt/e`, `/mnt/f`), so label changes don’t affect scripts.  

\- Keep paths lowercase for cross‑platform consistency.





