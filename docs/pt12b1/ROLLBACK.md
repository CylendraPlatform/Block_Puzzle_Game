# PT-12B1 Rollback Instructions

To revert all PT-12B1 changes and return cleanly to the PT-11 baseline (`517cdfdba68b6da00fe17a1ddccb59236517a1af`):

```sh
git checkout feat/pt-11-opening-sequence-difficulty
git branch -D feat/pt-12b1-levels-a31-a35
```
