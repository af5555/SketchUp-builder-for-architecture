# Codex SketchUp Bridge

这个小桥接插件的作用是：

```text
Codex/你写入 .rb 建模命令
        ↓
sketchup_bridge/commands
        ↓
SketchUp 插件每 1 秒检查一次
        ↓
执行 Ruby API 建模
        ↓
成功移动到 processed，失败移动到 failed，并写入 logs/bridge.log
```

## 一次性安装

方法 A：自动复制插件

1. 关闭 SketchUp。
2. 在 PowerShell 里运行：

   ```powershell
   cd "C:\Users\AFU\Documents\New project\sketchup_bridge"
   .\install_bridge.ps1
   ```

3. 重新打开 SketchUp。
4. 菜单里找到 `Extensions > Codex SketchUp Bridge > Start Listening`。

方法 B：手动复制插件

把下面两个项目复制到 SketchUp 的 `Plugins` 目录：

```text
C:\Users\AFU\Documents\New project\sketchup_bridge\plugin\codex_su_bridge.rb
C:\Users\AFU\Documents\New project\sketchup_bridge\plugin\codex_su_bridge\
```

常见 Windows 插件目录长这样：

```text
C:\Users\你的用户名\AppData\Roaming\SketchUp\SketchUp 2024\SketchUp\Plugins
```

不同版本只要把 `SketchUp 2024` 换成你的版本即可。

## 使用

1. 打开 SketchUp。
2. 点击 `Extensions > Codex SketchUp Bridge > Start Listening`。
3. 把 Ruby 建模命令放入：

   ```text
   C:\Users\AFU\Documents\New project\sketchup_bridge\commands
   ```

4. 插件会自动执行 `.rb` 文件。
5. 执行成功的文件会被移动到 `processed`，失败的会被移动到 `failed`。

## 测试

安装后可以直接点：

```text
Extensions > Codex SketchUp Bridge > Queue Sample Courtyard
```

如果桥正在监听，SketchUp 会自动生成一个简单庭院：铺装、水池、矮墙、廊架、树木占位和相机视角。

也可以手动把这个文件复制到 `commands`：

```text
C:\Users\AFU\Documents\New project\sketchup_bridge\examples\002_minimal_box.rb
```

或者用投递脚本：

```powershell
cd "C:\Users\AFU\Documents\New project\sketchup_bridge"
.\send_command.ps1 .\examples\002_minimal_box.rb
```

## 安全提醒

这个插件会执行 `commands` 文件夹里的 Ruby 代码。只运行你信任的脚本，不要把网上下载的未知 `.rb` 文件直接丢进去。
