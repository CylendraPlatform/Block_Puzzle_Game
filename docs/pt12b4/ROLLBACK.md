# PT-12B4 Rollback Instructions

To revert all PT-12B4 changes and return cleanly to the PT-12B3 commit (`9244b64e1541822aa6ddfe815201466ca7d5d86e`):

```sh
git checkout feat/pt-12b3-levels-a41-a45
git branch -D feat/pt-12b4-levels-a46-a50
```
