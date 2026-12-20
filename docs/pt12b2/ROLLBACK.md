# PT-12B2 Rollback Instructions

To revert all PT-12B2 changes and return cleanly to the PT-12B1 commit (`a87621a613140c445203e69d14fa534272e62cc3`):

```sh
git checkout feat/pt-12b1-levels-a31-a35
git branch -D feat/pt-12b2-levels-a36-a40
```
