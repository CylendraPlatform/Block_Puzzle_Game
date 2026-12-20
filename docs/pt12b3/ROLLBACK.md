# PT-12B3 Rollback Instructions

To revert all PT-12B3 changes and return cleanly to the PT-12B2 commit (`1259a234499bad04c403dc2b7a88b5b7f10e4daf`):

```sh
git checkout feat/pt-12b2-levels-a36-a40
git branch -D feat/pt-12b3-levels-a41-a45
```
