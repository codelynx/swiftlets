---
marp: true
theme: default
class: invert
paginate: true
backgroundColor: #1a1a1a
color: #e0e0e0
header: 'Swiftlets ワークショップ'
footer: 'SwiftでポートフォリオサイトをBuild | swiftlets.dev'
---

<!-- _class: lead -->
<!-- _paginate: false -->

# **Swiftlets**
## Swiftでポートフォリオサイトを構築しよう

*SwiftUIスタイルパターンによるWeb開発*

---

<!-- _header: '' -->

## ワークショップの目標

**Swiftを使ってダイナミックなWebサイトを構築する方法を学ぶ**。iOSデベロッパーが既存のスキルをWeb開発に活用できるようにします。

**形式**: ストーリー形式の導入 + 技術的詳解

---

## Benの紹介

あなたは**Ben**、ポートフォリオサイトを作りたいiOSデベロッパーです。

**Benの悩み**:
- 6ヶ月ごとに新しいJavaScriptフレームワークを学習
- SwiftとJSの間でコンテキストスイッチング
- Web上でSwiftの型安全性が使えない
- PHP/Node.jsのデプロイに苦労

**今日**: SwiftletsでSwiftを使ってポートフォリオを構築

---

## 今日作るもの

**パート1** (30分): ストーリーモード
- SwiftUIスタイルの構文によるホームページ
- ナビゲーション付きのAboutページ
- クエリパラメータを使った動的なプロジェクトページ
- CookieとStateを使ったお問い合わせフォーム

**パート2** (30分): 仕組みの解説
- サーバーアーキテクチャ (ルートごとのプロセス)
- ビルドシステムの内部構造
- CGI的なディレクトリ構造
- ルート解決
- Swiftlet間のデータ共有

---

<!-- _class: lead -->

# パート1
## Benのポートフォリオ構築の旅

---

## シーン1: Hello, World! 👋

**Benのタスク**: シンプルなホームページを作成

**所要時間**: 5分

---

### コード

```swift
// src/index.swift
import Swiftlets

@main
struct HomePage: SwiftletMain {
    var title = "Benのポートフォリオ"

    var body: some HTMLElement {
        VStack(spacing: 20) {
            H1("こんにちは、Benです! 👋")
            P("iOSデベロッパー。Swift愛好家。")
        }
    }
}
```

---

### Benが学んだこと

✅ **ファイルベースルーティング**: `src/index.swift` → `/`
✅ **SwiftUIスタイル構文**: 使い慣れた感じ!
✅ **設定不要**: Swiftコードを書くだけ

---

### ライブデモ

```bash
# サイトをビルド
./build-site sites/ben-portfolio

# サーバーを起動
./run-site sites/ben-portfolio

# http://localhost:8080/ にアクセス
```

**そのまま動く!** 🎉

---

## シーン2: Aboutページの追加

**Benのタスク**: ナビゲーション付きの2ページ目を作成

**所要時間**: 5分

---

### コード

```swift
// src/about.swift
import Swiftlets

@main
struct AboutPage: SwiftletMain {
    var title = "Benについて"

    var body: some HTMLElement {
        VStack(spacing: 30) {
            H1("私について")
            P("5年間iOSアプリを開発してきました...")

            Nav {
                Link(href: "/", "ホーム")
                Link(href: "/about", "About")
                Link(href: "/projects", "プロジェクト")
            }
        }
    }
}
```

---

### Benが学んだこと

✅ **各ファイル = 1つのルート**: `src/about.swift` → `/about`
✅ **ファイル構造がURLを定義**: ルーティング設定不要!
✅ **自動ルーティング**: ファイルを作るだけ

**魔法の仕組み**: `src/about.swift`を作成すれば、`/about`が自動的に作られる

---

## シーン3: 動的なプロジェクトページ

**Benのタスク**: クエリパラメータを使ったプロジェクト詳細ページを構築

**所要時間**: 8分

---

### コード (パート1)

```swift
// src/project.swift
import Swiftlets

@main
struct ProjectPage: SwiftletMain {
    @Query("id") var projectId: String?
    @Query("highlight") var shouldHighlight: String?

    var title: String {
        "プロジェクト: \(projectId ?? "不明")"
    }

    var body: some HTMLElement {
        Container {
            If(projectId == "weatherapp") {
                ProjectDetail(
                    name: "WeatherApp",
                    description: "CoreMLを使ったiOS天気アプリ",
                    tech: ["Swift", "CoreML", "SwiftUI"]
                )
            }
```

---

### コード (パート2)

```swift
            If(projectId == "taskmanager") {
                ProjectDetail(
                    name: "TaskManager",
                    description: "CloudKitを使った生産性アプリ",
                    tech: ["Swift", "CloudKit", "Combine"]
                )
            }

            If(shouldHighlight == "yes") {
                Div {
                    P("⭐ 注目プロジェクト!")
                        .style("background", "#fff3cd")
                        .style("padding", "10px")
                }
            }
        }
    }
}
```

---

### ヘルパー関数

```swift
@HTMLBuilder
func ProjectDetail(name: String, description: String, tech: [String])
    -> some HTMLElement
{
    VStack(spacing: 20) {
        H2(name)
        P(description)
        UL {
            ForEach(tech) { technology in
                LI(technology)
            }
        }
    }
}
```

---

### Benが学んだこと

✅ **`@Query` プロパティラッパー**: URLパラメータを抽出
✅ **型安全なルーティング**: `/project?id=weatherapp`
✅ **条件付きレンダリング**: `If`ヘルパー
✅ **コンポーザブルな関数**: `@HTMLBuilder`

---

### ライブデモ

異なるURLでテスト:

- `/project?id=weatherapp` → WeatherAppを表示
- `/project?id=taskmanager` → TaskManagerを表示
- `/project?id=weatherapp&highlight=yes` → ハイライト表示!

**型安全な動的コンテンツ** ✨

---

## シーン4: ステートを持つお問い合わせフォーム

**Benのタスク**: テーマ設定を記憶するお問い合わせフォームを追加

**所要時間**: 12分

---

### コード (パート1)

```swift
// src/contact.swift
import Swiftlets

@main
struct ContactPage: SwiftletMain {
    @FormValue("name") var visitorName: String?
    @FormValue("email") var email: String?
    @FormValue("message") var message: String?
    @Cookie("theme", default: "light") var theme: String?
    @Query("set-theme") var newTheme: String?

    var title = "Benに連絡"

    var body: ResponseBuilder {
        // テーマ切り替えの処理
        let currentTheme = newTheme ?? theme ?? "light"
```

---

### コード (パート2)

```swift
        // フォーム送信時にサンキューメッセージを表示
        if let name = visitorName, let msg = message {
            return ResponseWith {
                VStack(spacing: 20) {
                    H1("ありがとうございます、\(name)さん! 🎉")
                    P("メッセージを受け取りました:")
                    BlockQuote {
                        Text(msg)
                    }
                    .style("border-left", "4px solid #007bff")
                    .style("padding-left", "20px")
                    Link(href: "/contact", "別のメッセージを送る")
                }
            }
        }
```

---

### コード (パート3)

```swift
        // フォームを表示
        return ResponseWith {
            VStack(spacing: 30) {
                H1("お問い合わせ")

                // テーマ切り替え
                P("現在のテーマ: \(currentTheme)")
                HStack(spacing: 10) {
                    Link(href: "/contact?set-theme=light", "☀️ ライト")
                    Link(href: "/contact?set-theme=dark", "🌙 ダーク")
                }
```

---

### コード (パート4)

```swift
                // お問い合わせフォーム
                Form(action: "/contact", method: "POST") {
                    Input(type: "text", name: "name",
                          placeholder: "お名前")
                        .attribute("required", "true")
                    Input(type: "email", name: "email",
                          placeholder: "メールアドレス")
                        .attribute("required", "true")
                    TextArea(name: "message",
                             placeholder: "メッセージ")
                        .attribute("required", "true")
                        .attribute("rows", "5")
                    Button("送信", type: "submit")
                        .class("btn btn-primary")
                }
            }
        }
```

---

### コード (パート5 - 最終)

```swift
        .cookie("theme", value: currentTheme)
        .contentType("text/html; charset=utf-8")
    }
}
```

---

### Benが学んだこと

✅ **`@FormValue`**: POSTデータを抽出
✅ **`@Cookie`**: リクエスト間のステートを管理
✅ **`@Query`**: テーマ切り替えリンクを処理
✅ **`ResponseBuilder`**: 高度なレスポンス
✅ **型安全なフォーム**: 文字列パース不要!

---

### ライブデモ

1. `/contact`にアクセス
2. フォームに入力して送信 → パーソナライズされたサンキューページ
3. テーマ切り替えをクリック → Cookieが保持される!
4. ページを更新 → テーマが記憶されている!

**Swiftでステートフルなwebアプリ** 🎯

---

## パート1のまとめ

**Benが作ったもの**:
✅ ホームページ (`/`)
✅ Aboutページ (`/about`)
✅ 動的なプロジェクトページ (`/project?id=...`)
✅ Cookieを使ったお問い合わせフォーム (`/contact`)

**Benが学んだこと**:
- ファイルベースルーティング
- SwiftUIスタイルのプロパティラッパー (`@Query`, `@Cookie`, `@FormValue`)
- 型安全なHTML生成
- フォームとステート管理

---

<!-- _class: lead -->

# パート2
## 仕組みの解説

*技術的詳解*

---

## Benの疑問

> "これは素晴らしいけど、**実際どのように**動いているの?"

探索してみましょう:
1. サーバーアーキテクチャ
2. ビルドシステム
3. ディレクトリ構造
4. ルート解決
5. データ共有

---

## トピック1: サーバーアーキテクチャ

**重要な洞察**: 各ルートは関数ではなく、**独立した実行ファイル**!

**所要時間**: 8分

---

### リクエストの旅

```
ブラウザリクエスト
    ↓
Swiftletsサーバー (ポート8080)
    ↓
ルート解決 (.webbinを検索)
    ↓
Swiftletプロセスを起動
    ↓
stdin/stdoutでJSON通信
    ↓
HTMLレスポンス
    ↓
ブラウザ表示
```

---

### 例: サーバーが見るもの

```bash
sites/ben-portfolio/
├── web/
│   ├── index.webbin      # {"type":"executable","path":"index"}
│   ├── about.webbin
│   └── contact.webbin
└── bin/
    ├── index             # 実行ファイル (15MB)
    ├── about             # 実行ファイル (15MB)
    └── contact           # 実行ファイル (15MB)
```

**各ルート = 独立したプロセス**

---

### サーバーロジック (疑似コード)

```swift
func handleRequest(path: String) -> Response {
    // 1. .webbinファイルを検索
    let webbin = findWebbin(for: path)
    // "/about" → "web/about.webbin"

    // 2. 設定を読み込み
    let config = parseJSON(webbin)
    // {"type": "executable", "path": "about"}

    // 3. 実行ファイルを検索
    let executable = "bin/\(config.path)"
```

---

### サーバーロジック (続き)

```swift
    // 4. プロセスを起動
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)

    // 5. stdinでJSONリクエストを送信
    let request = Request(method: "GET", path: "/about", ...)
    process.standardInput = encode(request)

    // 6. stdoutからレスポンスを読み取り
    let output = process.standardOutput.readToEnd()
    return decode(output)
}
```

---

### なぜこのアーキテクチャ?

✅ **プロセス分離**: 1つのルートのクラッシュが他に影響しない
✅ **ホットリロード**: サーバー再起動なしで実行ファイルを置き換え
✅ **メモリ効率**: リクエスト後にプロセスが終了
✅ **スケーラブル**: 各ルートが異なる依存関係を使用可能

**トレードオフ**: リクエストごとにわずかな起動オーバーヘッド

---

## トピック2: ビルドシステム

**`./build-site`を実行すると何が起こる?**

**所要時間**: 10分

---

### ビルドプロセス: ステップ1

**Swiftファイルを発見**:

```bash
find sites/ben-portfolio/src -name "*.swift"

# 発見されたもの:
#   src/index.swift
#   src/about.swift
#   src/contact.swift
```

---

### ビルドプロセス: ステップ2

**各ファイルを実行ファイルにコンパイル**:

```bash
swiftc \
    -parse-as-library \
    -module-name Swiftlets \
    Sources/Swiftlets/Core/*.swift \
    Sources/Swiftlets/HTML/**/*.swift \
    sites/ben-portfolio/src/index.swift \
    -o sites/ben-portfolio/bin/index
```

**含まれるもの**:
- すべてのSwiftletsフレームワークコード
- 特定のSwiftlet
- 共有コンポーネント (存在する場合)

---

### ビルドプロセス: ステップ3

**.webbinマーカーを生成**:

```bash
echo '{"type":"executable","path":"index"}' \
  > web/index.webbin
```

**目的**: このルートが実行ファイルを使用することをサーバーに通知

---

### ビルドプロセス: ステップ4

**MD5チェックサムを計算** (セキュリティ):

```bash
md5 sites/ben-portfolio/bin/index \
  > sites/ben-portfolio/bin/index.md5
```

**目的**: 整合性検証 (オプション)

---

### ビルド出力

```
sites/ben-portfolio/
├── bin/
│   ├── index           # 15.2 MB
│   ├── index.md5
│   ├── about           # 15.1 MB
│   ├── about.md5
│   ├── contact         # 15.3 MB
│   └── contact.md5
└── web/
    ├── index.webbin
    ├── about.webbin
    └── contact.webbin
```

---

### なぜ実行ファイル1つあたり約15MB?

- Swift標準ライブラリ (動的リンク)
- すべてのSwiftletsフレームワークコード
- NIO HTTP依存関係
- 自己完結型だがSwiftランタイムが必要

**デプロイメントのトレードオフ**:
- **動的** (~15MB): サーバー上にSwiftランタイムが必要
- **静的** (100-150MB): Swift stdlib全体を埋め込み、ランタイム不要

---

## トピック3: ディレクトリ構造

**Swiftlets = モダンなCGI**

**所要時間**: 8分

---

### 伝統的なCGI (1990年代)

```
/cgi-bin/
├── index.pl       # Perlスクリプト
├── about.php      # PHPスクリプト
└── contact.py     # Pythonスクリプト
```

- Webサーバーがリクエストごとにスクリプトを実行
- 環境変数を読み取り
- stdoutに出力

---

### Swiftletsアプローチ (2024)

```
sites/my-site/
├── src/           # ソース (Webアクセス不可)
│   ├── index.swift
│   ├── about.swift
│   └── contact.swift
├── bin/           # 実行ファイル (Webアクセス不可)
│   ├── index
│   ├── about
│   └── contact
└── web/           # Webルート (公開)
    ├── index.webbin
    ├── styles/main.css
    └── images/logo.png
```

---

### CGIとの主な違い

1. **型安全性**: スクリプト言語 vs Swift
2. **コンパイル**: 事前コンパイル vs インタープリタ
3. **セキュリティ**: ソースがWebルートに入らない
4. **パフォーマンス**: コンパイル済みバイナリ
5. **モダンなプロトコル**: stdin/stdoutでJSON

**同じ精神、モダンな実行**

---

### .webbinファイル

```json
{
  "type": "executable",
  "path": "index"
}
```

**目的**:
- ルートマーカー (サーバーに「ここに実行ファイル」と通知)
- URL → 実行ファイルの場所をマッピング
- 拡張可能 (将来: `"type": "static"`, `"type": "proxy"`)

---

### セキュリティモデル

```
WEBルート (公開)            非公開
└── web/                   ├── src/     (ソース)
    ├── *.webbin           └── bin/     (実行ファイル)
    ├── *.css
    └── *.jpg
```

✅ `web/`のみアクセス可能
✅ 実行ファイルはサーバーが実行、ダウンロード不可
✅ ソースコードは公開されない

---

## トピック4: ルート解決

**サーバーはどのように実行ファイルを見つける?**

**所要時間**: 8分

---

### リクエスト例

```
GET /project?id=weatherapp
```

**サーバーの仕事**: このリクエストを処理する適切な実行ファイルを見つける

---

### 解決プロセス: ステップ1

**URLをパース**:

```swift
let url = "/project?id=weatherapp"
let path = "/project"
let query = ["id": "weatherapp"]
```

---

### 解決プロセス: ステップ2

**.webbinを検索**:

```swift
// まず完全一致を試行
if exists("web/project.webbin") {
    return loadWebbin("web/project.webbin")  // 見つかった!
}

// ディレクトリ内のindexを試行
if exists("web/project/index.webbin") {
    return loadWebbin("web/project/index.webbin")
}

// 見つからない
return notFound()  // 404
```

---

### 解決プロセス: ステップ3

**.webbin設定を読み込み**:

```swift
let webbin = parseJSON("web/project.webbin")
// {"type": "executable", "path": "project"}
```

---

### 解決プロセス: ステップ4

**実行ファイルを検索**:

```swift
let platform = detectPlatform()  // "macos/arm64"
let execPath = "bin/\(platform)/project"
// 結果: "bin/macos/arm64/project"
```

**プラットフォーム固有**: macOS/Linux、Intel/ARM用の異なるバイナリ

---

### 解決プロセス: ステップ5

**整合性を検証** (オプション):

```swift
let checksum = md5(execPath)
let expected = readFile("\(execPath).md5")
assert(checksum == expected)
```

---

### 解決プロセス: ステップ6

**実行**:

```swift
let process = Process()
process.executableURL = URL(fileURLWithPath: execPath)
process.standardInput = encode(request)
let output = process.standardOutput.readToEnd()
return decode(output)
```

---

### 特別なルート

- `/` → `web/index.webbin` → `bin/index`
- `/about/` → `web/about/index.webbin` → `bin/about/index`
- `/api/users.json` → `web/api/users.json.webbin` → `bin/api/users.json`

**異なるユースケースに対応する柔軟な命名**

---

### フォールバック: 静的ファイル

```swift
// .webbinが見つからない場合、静的ファイルを試行
if exists("web/\(path)") {
    return serveStaticFile("web/\(path)")
}
```

**例**:
- `/styles/main.css` → `web/styles/main.css`を配信
- `/images/logo.png` → `web/images/logo.png`を配信

---

## トピック5: データ共有

**課題**: 各Swiftletは独立したプロセス。どのようにデータを共有する?

**所要時間**: 6分

---

### アプローチ1: Cookie (クライアント側)

```swift
// ルート1: Cookieを設定
@main
struct LoginPage: SwiftletMain {
    var body: ResponseBuilder {
        ResponseWith { H1("ログインしました!") }
            .cookie("session", value: "abc123", httpOnly: true)
    }
}

// ルート2: Cookieを読み取り
@main
struct ProfilePage: SwiftletMain {
    @Cookie("session") var sessionId: String?

    var body: some HTMLElement {
        H1("セッション: \(sessionId ?? "なし")")
    }
}
```

---

### アプローチ2: 共有ストレージ (ファイルシステム)

```swift
// ルート1: データを保存
@main
struct SaveData: SwiftletMain {
    @FormValue("username") var username: String?

    var body: some HTMLElement {
        if let user = username {
            let data = user.data(using: .utf8)!
            let path = "sites/my-site/var/last-user.txt"
            try? data.write(to: URL(fileURLWithPath: path))
            return P("保存しました: \(user)")
        }
        return P("データなし")
    }
}
```

---

### アプローチ2 (続き)

```swift
// ルート2: データを読み取り
@main
struct ReadData: SwiftletMain {
    var body: some HTMLElement {
        let path = "sites/my-site/var/last-user.txt"
        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let user = String(data: data, encoding: .utf8) {
            return P("最後のユーザー: \(user)")
        }
        return P("データが見つかりません")
    }
}
```

---

### アプローチ3: 外部データベース

```swift
// SQLiteを使った疑似コード
import SQLite3

@main
struct UserAPI: SwiftletMain {
    @Query("id") var userId: String?

    var body: ResponseBuilder {
        let db = openDatabase("sites/my-site/var/users.db")
        if let id = userId {
            let user = queryUser(db, id: id)
            return ResponseWith { Pre(encodeJSON(user)) }
                .contentType("application/json")
        }
        return ResponseWith { Pre("IDなし") }.status(400)
    }
}
```

---

### ストレージ構造

```
sites/my-site/
├── src/          # ソースコード
├── bin/          # 実行ファイル
├── web/          # 公開ファイル
├── var/          # 可変データ
│   ├── sessions/
│   ├── uploads/
│   └── cache/
└── res/          # リソース
    └── config.json
```

**規約**: 可変データには`var/`、設定には`res/`を使用

---

### 将来: SwiftletContext API

```swift
// 計画中 (未実装)
@main
struct FuturePage: SwiftletMain {
    @Environment(\.context) var context: SwiftletContext

    var body: some HTMLElement {
        let config = context.resource("config.json")
        context.storage.write("key", value: "data")
        // ...
    }
}
```

**近日公開**: リソースとストレージの統一API

---

## パート2のまとめ

**カバーした技術概念**:
✅ サーバーアーキテクチャ (ルートごとのプロセス)
✅ ビルドシステム (swiftc + .webbin)
✅ CGI的な構造 (モダン & セキュア)
✅ ルート解決 (URL → 実行ファイル)
✅ データ共有 (Cookie、ファイル、データベース)

---

## Benの理解

> "動くだけじゃなく、**どのように**動くかが分かった!"

- アーキテクチャはホットリロードと分離に合理的
- CGIのモダン版、高速で型安全
- プロセスモデルは起動時間と引き換えに信頼性を提供

**BenはSwiftで本格的なWebアプリを構築する準備ができた** 🚀

---

<!-- _class: lead -->

# ワークショップ完了!

## 学んだこと

---

## 習得したスキル

**パート1**: 実践
- ファイルベースルーティング
- SwiftUIスタイルのプロパティラッパー
- 型安全なHTML生成
- フォームとステート管理

**パート2**: 深い知識
- サーバー内部構造
- ビルドプロセス
- アーキテクチャの決定
- データ共有パターン

---

## 次のステップ

1. **探索**: `/showcase`でより多くのコンポーネントをチェック
2. **学習**: `sites/swiftlets-site/`のソースを読む
3. **構築**: 自分のサイトを作成
4. **共有**: 本番環境にデプロイ!

---

## リソース

**ドキュメント**: [github.com/codelynx/swiftlets](https://github.com/codelynx/swiftlets)
**例**: `sites/swiftlets-site/` (このサイト!)
**コミュニティ**: GitHub Discussions

**ライセンス**: MIT

---

<!-- _class: lead -->
<!-- _paginate: false -->

# **ありがとうございました!**

## 質問はありますか?

*SwiftでWebアプリを作る準備はできましたか?*

**ビルドを始める**: `./build-site sites/my-site`
**参加する**: github.com/codelynx/swiftlets

---

<!-- _class: lead -->
<!-- _paginate: false -->
<!-- _footer: '' -->

# ボーナス: クイックリファレンス

*コマンドチートシート*

---

## 必須コマンド

```bash
# サイトをビルド
./build-site sites/my-site

# サーバーを起動
./run-site sites/my-site

# ビルドと起動を組み合わせ
./run-site sites/my-site --build

# すべて強制再ビルド
./build-site sites/my-site --force

# カスタムポート
./run-site sites/my-site --port 3000
```

---

## プロパティラッパー

```swift
@Query("name") var name: String?              // URLパラメータ
@FormValue("email") var email: String?        // POSTデータ
@Cookie("session") var session: String?       // Cookie
@JSONBody<User>() var user: User?             // JSONボディ
@Environment(\.request) var request: Request  // 完全なリクエスト
```

---

## 共通パターン

```swift
// 条件付きレンダリング
If(condition) {
    Content()
}

// リスト
ForEach(items) { item in
    LI(item.name)
}

// レイアウト
VStack(spacing: 20) { /* ... */ }
HStack { /* ... */ }
Container(maxWidth: .large) { /* ... */ }
```

---

## レスポンス修飾子

```swift
ResponseWith {
    H1("Hello")
}
.contentType("text/html; charset=utf-8")
.cookie("name", value: "value")
.header("X-Custom", value: "value")
.status(200)
```

---

<!-- _class: lead -->
<!-- _paginate: false -->

# ワークショップ終了

*Happy coding with Swiftlets! 🎉*

**swiftlets.dev**
