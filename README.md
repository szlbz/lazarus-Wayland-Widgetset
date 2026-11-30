Lazarus 4.8 初步实现直接使用 Wayland 接口，其核心优势在于绕过了 GTK2/3 这一中间层，从而避免了它们与 Wayland 原生协议之间的“翻译损耗”和兼容性包袱。
## 测试环境：
- lazarus 4.8
- fpc trunk(3.3.1)
- ubuntu 26.4
- cpu: aarch64/x86_64

## 使用：
编译器选项-->“自定义选项”填以下参数：
```pascal
-dCD_Wayland -dWLDEMO_AUTOTEST -Fi$(LazarusDir)/lcl/include
```
<img width="1204" height="797" alt="QQ_2026-11-30_17-22-47" src="https://github.com/user-attachments/assets/2ddfd974-f541-448e-87bf-e6cb43820930" />

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/d27f489a-8bc9-47db-8e36-27ebfd5721a2" />
<img width="1153" height="937" alt="image" src="https://github.com/user-attachments/assets/efefc209-5d60-4536-96bd-0354e62634ac" />
