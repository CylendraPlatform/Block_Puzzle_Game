# PT-12B5 Rollback Instructions

To revert all PT-12B5 changes and return cleanly to the PT-12B4 commit (`a044c40d125a0220aac88dcf2d9db32b3c03f2f0`):

```sh
git checkout feat/pt-12b4-levels-a46-a50
git branch -D feat/pt-12b5-levels-a51-a55
```
