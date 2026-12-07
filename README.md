# 语雀文档 / 知识库 → Markdown 下载工具

把语雀上**公开**的单篇文档或整个知识库抓下来，转成可离线阅读的 Markdown 文件夹。图片默认下载到本地 `assets`，正文用相对路径，拷走就能看。

当前版本：**v1.0.0**

## 快速开始

Windows 用户下载 release 里的 `yuque-md-1.0.0-windows-x64.zip`，解压后双击 `yuque_md.exe`：

```
网址: https://www.yuque.com/zerd-xinghai/cloud/210b333a03cbdf945f32b2bd6d6f14aa
输出目录（回车=当前目录）:
```

命令行等价写法：

```bat
yuque_md.exe <网址> [输出目录] [选项]
```

```bash
# 源码运行（需 Python 3.8+）
pip install beautifulsoup4
python yuque_md.py <网址> [输出目录]
```

## 支持的网址

| 输入 | 行为 |
| --- | --- |
| `https://www.yuque.com/<用户>/<知识库>/<doc-slug>` | 只下这一篇，输出 `<标题>.md` |
| `https://www.yuque.com/<用户>/<知识库>` | 递归下载整个知识库，按目录层级建文件夹 |

## 选项

| 参数 | 说明 |
| --- | --- |
| `--remote`（别名 `--no-images`） | 不下载图片，正文保留网络链接 |
| `--workers N` | 并发线程数，默认 4 |
| `--force` | 覆盖已存在文件（默认跳过，可断点续传） |
| `--all` | 在文档页上也触发整库下载 |
| `-v`, `--version` | 打印版本号 |
| `-h`, `--help` | 打印完整用法 |

## 输出结构

```
输出目录/
├── README.md                     # 知识库根节点正文
├── _目录.md                      # 按层级缩进的索引，带相对链接
├── _未下载清单.md                # 失败的篇目（标题 / 网址 / 原因）
├── day01_Shell脚本编程之基础语法.md
├── day01_Shell脚本编程之基础语法.assets/
│   └── 1763026587198-4847b494-....png
└── 02_文件与目录/day02_....md
```

- 每篇 md 同级建 `<md 文件名>.assets/`，图片改写为 `xxx.assets/文件名`，不依赖网络。
- `--remote` 时不留 `.assets`，正文保持 `https://cdn.nlark.com/...` 原链。
- 图片名按 URL 生成唯一名，同名不互相覆盖；同一张图在不同文档里各存一份。

## 实现要点

- 语雀页面内嵌 `window.appData = JSON.parse(decodeURIComponent("..."))`，从中取 `doc.id` / `doc.title` / `book.id` / `book.toc`。
- 正文走 `https://www.yuque.com/api/docs/{doc_id}?book_id={book_id}`，必须带 `Referer`，返回 lake HTML。
- lake HTML 的 `<card type="codeblock|image|hr|math">` 是语雀自定义标签，pandoc 会整段丢弃，因此自己写了块级 / 内联遍历渲染器。
- 除 `beautifulsoup4` 外全部使用标准库（`urllib`、`concurrent.futures`），便于打包成单文件 exe。

## 已知限制

- 设置访问密码的文档抓不到（403），只会进 `_未下载清单.md`。
- 第三方图床（如 `mintcdn.com`）403 时保留远程链接，不中断流程。
- 仅支持公开内容，登录态 / 私密知识库不在支持范围。

## 自己打包

```bat
build.bat        :: Windows，产物 dist\yuque_md.exe
```

```bash
bash build.sh    # Linux / macOS
```

或手动：

```bash
pyinstaller --onefile --clean --console --name yuque_md yuque_md.py
```

## 文件说明

| 文件 | 说明 |
| --- | --- |
| `yuque_md.py` | 源码，仅依赖 beautifulsoup4 |
| `使用说明.txt` | 给 exe 使用者的简明说明 |
| `CHANGELOG.md` | 版本变更记录 |
| `requirements.txt` | 依赖清单 |
| `build.bat` / `build.sh` | 一键打包脚本 |