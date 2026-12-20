# PT-12B6 Rollback Instructions

To revert all PT-12B6 changes and return cleanly to the PT-12B5 commit (`a3c797c742be9123656d994acfcc9e222d9d91e0`):

```sh
git checkout feat/pt-12b5-levels-a51-a55
git branch -D feat/pt-12b6-levels-a56-a60
```
