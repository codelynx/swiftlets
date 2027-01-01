# Swiftlets

[English](README.md) · [CLI ガイド](docs/guides/reference/cli.md) · [v0.3.0 リリースノート](https://github.com/codelynx/swiftlets/releases/tag/v0.3.0)

**HTMLファイルを書くように、SwiftでWebサイトを構築。** `src/hello.swift` にページを書けば、URL は `/hello` です。ページごとにルートを登録する必要はありません。

> [!WARNING]
> v0.3.0 はローカルでの開発・評価向けです。本番環境での負荷試験、デプロイ、ロールバックの検証が残っています。

## 最初のページ

`swiftlets new` が作るトップページ（`src/index.swift`）の全文です。

```swift
import Swiftlets

@main
struct HomePage: SwiftletMain {
    let title = "My Website"

    var body: some HTMLElement {
        H1("Hello, World!")
        P("Welcome to my website.")
    }
}
```

ブラウザのタブには「My Website」と表示され、`<body>` の中には次の HTML が入ります。

```html
<h1>Hello, World!</h1><p>Welcome to my website.</p>
```

## 手元で動かす

macOS または Linux に Swift 6 以降と Git を用意し、空のディレクトリで実行します。

```sh
git clone --branch v0.3.0 --depth 1 https://github.com/codelynx/swiftlets.git
./swiftlets/install-cli.sh "$PWD/tools"
export PATH="$PWD/tools:$PATH"
swiftlets --version
swiftlets new MyWebsite
cd MyWebsite
swiftlets build
swiftlets serve
```

[トップページ](http://127.0.0.1:8080/)を開きます。8080 番が使用中なら `swiftlets serve --port 8081` を使い、以降の URL も 8081 番に読み替えてください。サーバーを止めるには **Ctrl+C** を押します。

`export` の設定はこのターミナルでのみ有効です。継続して使う場合は、`tools/` の絶対パスをシェルの `PATH` に追加してください。ページのビルドには Swift と `tools/` 内のファイル一式が必要です。

## 名前に応じて挨拶を変える

`index.swift` と同じディレクトリに `hello.swift` を作ります。

```swift
import Swiftlets

@main
struct HelloPage: SwiftletMain {
    let title = "Greeting"
    @Query("name") var name: String?

    var body: some HTMLElement {
        if let name, !name.isEmpty {
            H1("Hello, \(name)!")
        } else {
            H1("Hello!")
        }
        A(href: "/", "Home")
    }
}
```

サーバーを動かしたまま、別のターミナルで `MyWebsite/` に移動し、`../tools/swiftlets build` を実行します。

- [名前なし](http://127.0.0.1:8080/hello) → Hello!
- [名前を Kaz に指定](http://127.0.0.1:8080/hello?name=Kaz) → Hello, Kaz!

名前を変えるだけなら、再ビルドは不要です。Swift のコードを編集したら、ビルドしてブラウザを再読み込みします。CSS の変更は再読み込みだけで反映されます。

## ファイルと URL の関係

| ファイル | URL | 用途 |
| --- | --- | --- |
| `src/index.swift` | `/` | トップページ |
| `src/hello.swift` | `/hello` | 挨拶のページ |
| `src/about/index.swift` | `/about/` または `/about` | 紹介ページ |
| `src/shared/SiteHeader.swift` | なし | 共通メニューなどの部品 |
| `web/site.css` | `/site.css` | 静的なスタイルシート |

**ビルド時**に、各ページをフレームワークや対象の共通部品と一緒にコンパイルします。`src/hello.swift` からは、実行ファイル `bin/hello` と、ルートの目印になる `web/hello.webbin` ができます。

**リクエスト時**に、サーバーは `/hello` に対応する目印を確認し、`bin/hello` を起動します。プログラムがリクエストを受け取り、生成した HTML をサーバー経由でブラウザに返します。CSS などの静的ファイルはサーバーが直接返します。

共通メニューは各ページの `body` に `SiteHeader()` と書いて使えます。[レイアウトと CSS の共有例](docs/guides/reference/cli.md#share-a-page-layout)もご覧ください。

## さらに詳しく

- [Qiita でフォームと共通メニューを作る](https://qiita.com/codelynx/items/6c75aa2f37febaa4f53b)（記事では執筆時のコミットを使用）
- [Route Guide で URL とファイルの対応を試す](sites/route-guide/)
- [プロジェクトの目標](docs/mission.md)

Swiftlets はブログやポートフォリオ、ドキュメントサイトなどに向いています。動的なページへのリクエストごとにプログラムを起動するため、大量のアクセスを処理するサービスや、接続を維持するチャットには不向きです。

## ライセンス

Swiftlets は [MIT ライセンス](LICENSE) のもとで公開されています。
