@echo off
setlocal
rem ===== Change the repository name here if you like =====
set "REPO=scanner"
cd /d "%~dp0"

where git >nul 2>nul || (echo [X] Git not found. Run: winget install Git.Git & goto end)
where gh >nul 2>nul || (echo [X] GitHub CLI not found. Run: winget install GitHub.cli & goto end)
if not exist index.html (echo [X] index.html not found. Put this file next to index.html & goto end)

gh auth status >nul 2>nul || gh auth login --web --git-protocol https
gh auth status >nul 2>nul || (echo [X] Login failed & goto end)
gh auth setup-git

if not exist .git git init -b main
git config user.name >nul 2>nul || for /f "delims=" %%i in ('gh api user --jq .login') do git config user.name "%%i"
git config user.email >nul 2>nul || for /f "delims=" %%i in ('gh api user --jq ".id"') do for /f "delims=" %%j in ('gh api user --jq .login') do git config user.email "%%i+%%j@users.noreply.github.com"

git add -A
echo.
echo ===== Files to be uploaded (PUBLIC, anyone can see) =====
git ls-files
echo =========================================================
echo Press any key to upload, or close this window to cancel.
pause >nul

git diff --cached --quiet || git commit -m "update %date% %time%"

git remote get-url origin >nul 2>nul
if errorlevel 1 (
  gh repo create "%REPO%" --public --source=. --remote=origin --push || (echo [X] Could not create repository. Try another REPO name. & goto end)
) else (
  git push -u origin main || (echo [X] Push failed, see the message above. & goto end)
)

rem Turn on GitHub Pages (fails harmlessly if already on)
gh api -X POST "repos/{owner}/{repo}/pages" -f "source[branch]=main" -f "source[path]=/" >nul 2>nul

echo.
echo [OK] Uploaded. Your site (first time takes 1-3 minutes):
gh api "repos/{owner}/{repo}/pages" --jq .html_url

:end
echo.
pause
