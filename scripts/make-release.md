```bash
cd submodules/locales
git fetch upstream
git checkout ctan
git merge upstream/master
git push
cd ../..

git submodule update --init --remote --checkout submodules/*

python3 scripts/update_bibtex_data.py
python3 scripts/update_latex_data.py
python3 scripts/collect_journal_abbrevs.py

busted --run citeproc
busted

l3build tag x.x.x
git commit -a -m "Bump to vx.x.x"
git push

git tag vx.x.x
git push origin vx.x.x
```
