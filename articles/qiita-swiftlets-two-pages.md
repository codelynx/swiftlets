# HTMLファイルを書くように、SwiftでWebサイトを構築

> **[GitHub で Swiftlets を見る](https://github.com/codelynx/swiftlets)** · [日本語 README](https://github.com/codelynx/swiftlets/blob/main/README-JA.md)

**SwiftUIのような書き方で、WebサイトもSwiftで作れたらいいのに、と思ったことはありませんか？**

たとえば、ブログの新着記事を一覧にするページ。見出しは `H1("新着記事")` と書いて、記事の一覧はSwiftの `for` 文で並べる。どのページにも出てくるメニューは `SiteHeader()` という部品にしておく。そんなふうに、HTMLの構造をSwiftのDSLで書けたら、ちょっと楽しそうです。

もう一つ、私が気に入っているのは、昔ながらのHTMLで作ったサイトの、ページの探しやすさです。URLを見れば、どのフォルダのどのファイルを開けばよいか、だいたい見当がつきます。

## index.html を index.swift に置き換えたら？

たとえば、`/about/` に「このサイトについて」というページを作るなら、`about/index.html` というファイルを用意します。では、これを `about/index.swift` に置き換えたら、どうでしょうか。

ここで気になるのは、**そのSwiftのコードを、いつ実行するか**です。

サイトをビルドするときにSwiftのコードを実行して、できあがったHTMLを保存しておく。「このサイトについて」なら、それで十分です。

ところが、直前のページで入力してもらった名前を使って「こんにちは、〇〇さん！」と表示したいとしたら？　サイトをビルドする時点では、誰がどんな名前を入力するかは、まだわかりません。

そこで、ビルドするときには、ページごとに実行ファイルを作っておきます。そして、ブラウザからリクエストが届いたときに、そのページのプログラムを実行してHTMLを生成します。

この仕組みとSwiftのDSLを組み合わせたのが、いま開発している [Swiftlets](https://github.com/codelynx/swiftlets) です。ファイルを置く場所でURLが決まり、そのファイルに書いたSwiftのコードで、リクエストに応じて表示する内容を変えられます。

## 静的HTML、CGI、Swiftletsを比べてみる

同じ `/hello` というURLに、3通りの方法で挨拶のページを用意したとします。ブラウザから `GET /hello?name=Kaz` で名前を渡したとき、サーバーは何を返すでしょうか。

```mermaid
flowchart LR
    A["静的HTML<br/>hello.html を読む"] --> X["こんにちは！"]
    B["CGI<br/>hello.cgi を起動"] --> Y["こんにちは、<br/>Kazさん！"]
    C["Swiftlets<br/>bin/hello を起動"] --> Y
```

静的HTMLの場合、サーバーは保存済みのHTMLをそのまま返します。CGIとSwiftletsの場合は、リクエストを受け取ったプログラムが名前を読み、挨拶を組み立てます。

SwiftletsがCGIから借りたのは、リクエストごとにプログラムを起動するという発想です。CGIでもSwiftで書いたプログラムを実行できます。Swiftletsではさらに、`src/hello.swift` を置けば、ビルドの仕組みがページをコンパイルし、`/hello` から呼び出せるようにします。

## ブラウザにページが届くまで

たとえば、`/hello?name=Kaz` を開いてみます。サーバーは `/hello` を手がかりにページを選び、選ばれたページが `name=Kaz` を使って挨拶を作ります。

```mermaid
flowchart TD
    B["ブラウザ"] -->|"GET /hello?name=Kaz"| S["Swiftletsサーバー<br/>/hello のページを探す"]
    S -->|"起動してリクエストを渡す"| P["bin/hello<br/>名前からHTMLを生成"]
    P -->|"ステータス・ヘッダー<br/>HTML"| R["Swiftletsサーバー"]
    R -->|"200 OK ＋ HTML"| U["ブラウザ"]
```

ブラウザには「こんにちは、Kazさん！」と表示されます。図の `bin/hello` は、あらかじめ `src/hello.swift` をコンパイルして作った実行ファイルです。

まずはトップページにあたる `src/index.swift` を見てください。これで1ページ分のすべてです。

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

Swiftを書いている方なら、ここでちょっと引っかかるかもしれません。**トップページに `@main` がある。では、2ページ目にも `@main` を書くのか？**

書きます。Swiftletsでは、ページを1枚追加すると、実行ファイルも1つ増えます。

今回は名前を入力するページと、挨拶を返すページを作ります。メニューとCSSは共通にします。最後に、ブラウザで送信ボタンを押したとき、サーバーの中で何が起きるのかを追いかけてみましょう。

## まず1枚、動かしてみる

macOSまたはLinuxで、Swift 6以降とGitを使います。空の作業用ディレクトリで次のコマンドを実行してください。ここでは[記事で使用した版](https://github.com/codelynx/swiftlets/tree/f07f6757e332c962914f5a1f4ff8c77b7023f85d)に揃えています。

```sh
git clone --branch develop https://github.com/codelynx/swiftlets.git
git -C swiftlets checkout --detach f07f6757e332c962914f5a1f4ff8c77b7023f85d
./swiftlets/install-cli.sh "$PWD/tools"
export PATH="$PWD/tools:$PATH"
swiftlets new Greetings
cd Greetings
swiftlets build
swiftlets serve
```

[http://127.0.0.1:8080/](http://127.0.0.1:8080/) を開くと「Hello, World!」と表示されます。`swiftlets new` が生成した `src/index.swift` が、冒頭のコードです。

8080番ポートが使用中なら、`swiftlets serve --port 8081` で起動し、以降のURLのポート番号も8081に読み替えてください。

ブラウザでページのソースを見ると、`body` の中には次のように出力されています。

```html
<h1>Hello, World!</h1><p>Welcome to my website.</p>
```

いったんCtrl+Cでサーバーを止めます。ここからは `Greetings` ディレクトリで作業します。

## Swiftなのに、なぜHTMLのように書けるのか

`H1("Hello, World!")` は、見出しを表すSwiftの値を作る式です。次の行の `P` も同じです。では、2つの式を並べただけで、どうして1つの `body` になるのでしょうか。

ここで使っているのがSwiftのResult Builderです。Swiftletsでは、`body` の宣言に `HTMLBuilder` というResult Builderを指定しています。コンパイラは、並んだ式をまとめる処理を組み立てます。ページの実行時には、見出しと段落が書いた順にHTMLになります。

このように、特定の分野の処理をその分野の言葉で書ける仕組みをDSLと呼びます。SwiftUIに慣れた方にはおなじみの書き方ですが、ここで使うのは `H1`、`P`、`Nav` といったHTMLの要素です。見た目はCSSで整えます。

## フォルダ構成とURLの対応

これから作るサイトの `Greetings/` には、手書きするファイルが4つあります。ブラウザからアクセスできるURLは、図の右側の3つです。

```mermaid
flowchart LR
    Home["src/index.swift"] --> U1["/"]
    Hello["src/hello.swift"] --> U2["/hello"]
    CSS["web/site.css"] --> U3["/site.css"]
    Layout["src/shared/<br/>SiteLayout.swift"] -.- Private["共通部品<br/>URLなし"]
    classDef url fill:#d9f5ec,stroke:#207961,color:#123b30
    class U1,U2,U3 url
```

たとえば、`/hello` を開くと、`hello.swift` から作ったプログラムが生成したHTMLが届きます。Swiftのソースや共通部品は公開されません。一方、`web/` に置くCSSは、ブラウザがファイルを直接取得します。

## 2枚のページに同じメニューを載せる

最初に `mkdir -p src/shared web` を実行します。次のコードを **`src/shared/SiteLayout.swift`** に保存してください。

```swift
import Swiftlets

protocol SitePage: SwiftletMain {}

extension SitePage {
    var stylesheets: [String] { ["/site.css"] }
}

struct SiteLayout<Content: HTMLElement>: HTMLComponent {
    @HTMLBuilder var content: Content

    var body: some HTMLElement {
        Header {
            Nav {
                A(href: "/", "ホーム")
                A(href: "/hello", "ご挨拶")
            }
        }
        Main { content }
    }
}
```

ここでは、サイトで共通にしたいものを2つに分けました。

- `SitePage` に準拠すると、HTMLの `head` に共通のスタイルシートへのリンクが入ります。
- `SiteLayout { … }` で囲むと、本文の上にメニューが付きます。呼び出し側が書いた内容は `Main` の中に入ります。

たとえば、印刷用のページでは、同じCSSを使いながらメニューだけを省けます。そのページでは `SiteLayout` を呼ばなければよいわけです。

**`web/site.css`** には次の内容を書きます。

```css
body { max-width: 38rem; margin: 3rem auto; padding: 0 1rem; font: 1.1rem/1.6 system-ui; }
nav { display: flex; gap: 1rem; border-bottom: 1px solid #bbb; padding-bottom: 1rem; }
a { color: #00665d; }
input, button { font: inherit; margin: .3rem; }
```

## 1枚目から2枚目へ名前を渡す

まず、**`src/index.swift`** を書き換えます。

```swift
import Swiftlets

@main
struct HomePage: SitePage {
    let title = "お名前は？"

    var body: some HTMLElement {
        SiteLayout {
            H1("お名前は？")
            Form(action: "/hello", method: "GET") {
                Label("名前", for: "name")
                Input(name: "name").id("name")
                Button("挨拶する", type: "submit")
            }
        }
    }
}
```

次に、**`src/hello.swift`** を新しく作ります。ここにも `@main` が登場します。

```swift
import Swiftlets

@main
struct HelloPage: SitePage {
    let title = "ご挨拶"
    @Query("name") var name: String?

    var body: some HTMLElement {
        SiteLayout {
            if let name, !name.isEmpty {
                H1("こんにちは、\(name)さん！")
            } else {
                H1("こんにちは！")
            }
            A(href: "/", "名前を入力し直す")
        }
    }
}
```

`swiftlets build`、`swiftlets serve` の順に実行し、[トップページ](http://127.0.0.1:8080/) から「〇〇」と入力してみてください。「こんにちは、〇〇さん！」と表示されます。[名前を指定せずに開く](http://127.0.0.1:8080/hello)と、今度は「こんにちは！」だけになります。

ここで、少し変わった名前を試してみましょう。入力欄に `A&B` と入れて送信します。

| どこを見るか | 何が見えるか |
| --- | --- |
| ブラウザのアドレス欄 | `/hello?name=A%26B` |
| ページのHTMLソース | `<h1>こんにちは、A&amp;Bさん！</h1>` |
| ブラウザの画面 | こんにちは、A&Bさん！ |

同じ「&」に対して、行きはブラウザがURL用にエンコードし、帰りはSwiftletsがHTML用にエスケープしています。Swiftのコードで `name` を読むときは、普通の文字列 `A&B` です。GETフォームの値はURLに残るので、試すときは架空の名前を使ってください。

## ビルドすると何が増えたのか

別のターミナルで `Greetings` に移動し、`ls src bin web` を実行してみてください。

| URL | ソース | 実行ファイル | ルートの目印 |
| --- | --- | --- | --- |
| `/` | `src/index.swift` | `bin/index` | `web/index.webbin` |
| `/hello` | `src/hello.swift` | `bin/hello` | `web/hello.webbin` |
| `/site.css` | `web/site.css` | なし | なし |

### 1つのページに、なぜ3つのファイルがあるのか

`/hello` を例に、同じ名前を持つ3つのファイルを見てみましょう。

- **`src/hello.swift` は、ソースコードです。** 挨拶の文言や、名前が空だったときの処理を変えるなら、このファイルを編集します。保存しただけでは、サーバーはまだ前回ビルドしたプログラムを使います。
- **`web/hello.webbin` は、サーバーがページを見つけるための目印です。** 拡張子に「bin」と付いていますが、中身は短いテキストです。サーバーはこのファイルの存在を確認し、同じ相対パスを使って `bin/hello` を探します。実行ファイルの場所が中に書いてあるわけではありません。
- **`bin/hello` は、コンパイル済みの実行ファイルです。** 拡張子はありません。リクエストが届くたびにサーバーがこれを起動し、名前を含むリクエストを渡します。ブラウザに届くのは、このプログラムが生成したHTMLです。

**1枚のページができてから、ブラウザに届くまで**

```mermaid
flowchart TD
    subgraph Build["ビルドで用意するもの"]
        A["src/hello.swift"] -->|"swiftlets build"| F["目印：web/hello.webbin<br/>実行ファイル：bin/hello"]
    end
    subgraph Request["リクエストを処理する側"]
        S["Swiftletsサーバー<br/>GET /hello"] --> M["web/hello.webbin<br/>の存在を確認"]
        M --> E["bin/hello を起動"]
        E --> R["HTMLをブラウザに返す"]
    end
    F ~~~ S
```

ビルド時には1つのページから2つのファイルができます。リクエストが届くと、サーバーはまず目印を確認し、次に実行ファイルを起動します。

では、目印の中には何が入っているのでしょうか。`Greetings` で次のコマンドを試してみてください。

```sh
cat web/hello.webbin
file bin/hello
```

最初のコマンドで表示される32桁の16進数は、ビルド時に実行ファイルから計算したチェックサムです。ビルドツールはこれを使って、生成したファイルが後から変更されていないかを確認します。サーバーがリクエストごとにこの値を照合することはありません。2つ目のコマンドでは、macOSならMach-O、LinuxならELFという実行ファイルの形式を確認できます。

この例では、目印と実行ファイルのどちらが欠けても `/hello` は404になります。また、`web/` に置かれていても、`/hello.webbin` をブラウザから直接読むことはできません。リンク先に指定するのは **`/hello`** です。

### なぜ bin/ を直接探さないのか

「`/hello` に対して `bin/hello` を実行するだけなら、`.webbin` は要らないのでは？」と思うかもしれません。

たしかに、`bin/` に置く実行ファイルをすべてWebページとして扱う設計なら、それでも動きます。違いが出るのは、たとえば記事一覧を作り直すための作業用プログラム `bin/reindex` を置いたときです。

| `/reindex` にアクセスしたら？ | 結果 |
| --- | --- |
| `bin/` の実行ファイルをすべてページとして扱う場合 | 作業用プログラムまで起動する |
| 今のSwiftletsで `web/reindex.webbin` がない場合 | ほかに該当するページがなければ404を返す |

つまり、**実行ファイルがあることと、URLから呼び出せることを区別する**のが、この目印の役割です。普段はビルド時に自動で作られます。配布時には実行ファイルと目印をセットで扱う必要があります。

目印はルートを選ぶためのものです。誰がアクセスできるかを制限する機能はありません。作業用のプログラムはサイトの外に置いておくのが無難です。

### ページごとにコンパイルする

`swiftlets build` は、ページごとにSwiftコンパイラを呼び出します。1回のコンパイルに渡すのは、該当するページ、Swiftlets本体のソース、そしてそのページから使える共通ファイルです。これらをページ単位でまとめてコンパイルします。冒頭の `@main` が2つあっても問題にならないのは、別々にコンパイルしているからです。

### 2枚のページをビルドする流れ

```mermaid
flowchart TD
    Home["src/<br/>index.swift"] --> C1["swiftc<br/>トップ"]
    Shared["共通<br/>ソース"] --> C1 --> Index["bin/index"]
    Shared --> C2["swiftc<br/>挨拶"]
    Hello["src/<br/>hello.swift"] --> C2 --> Greeting["bin/hello"]
    classDef output fill:#d9f5ec,stroke:#207961,color:#123b30
    class Index,Greeting output
```

図の「共通ソース」は、Swiftlets本体と `src/shared/SiteLayout.swift` です。2つのページをコンパイルするときに、それぞれ同じ共通ソースを使います。一方、`src/hello.swift` を変更したときに作り直すのは `bin/hello` だけです。

では、共通メニューを表示するたびに、もう1つプログラムを起動するのでしょうか。メニューのコードはすでに各実行ファイルに組み込まれているので、ページ内で普通のSwiftコードとして実行されます。

この方式の特徴がよく分かるのが、次の実験です。サーバーは起動したままで、Swiftのコードを変更するたびに、2つ目のターミナルから `../tools/swiftlets build` を実行します。

| 変更したところ | ビルド結果 |
| --- | --- |
| `src/hello.swift` の挨拶 | 1ページをビルド、1ページをスキップ |
| `src/shared/SiteLayout.swift` のメニュー | 2ページともビルド |
| `web/site.css` のリンクの色 | ビルド不要。ブラウザを更新 |

共通ファイルの範囲はフォルダで決まります。`src/shared/` の変更は、その部品を直接使っていないページにも影響します。記事だけで使う部品なら、`src/articles/shared/` に置くと、再ビルドの範囲を記事のフォルダ以下に絞れます。

## サーバーとページがやり取りするJSON

サーバーはページの標準入力にリクエストを送り、標準出力から応答を読み取ります。どちらもJSONです。Swiftletsでは `SwiftletMain` がこの入出力を引き受けるので、ページ側では `@Query("name")` で名前を取り出せます。

ブラウザから `/hello?name=Kaz` を開いたとき、`bin/hello` の標準入力には次のようなJSONが届きます。読みやすいように整形し、HTTPヘッダーは1つだけ残しました。

```json
{
  "method": "GET",
  "url": "/hello?name=Kaz",
  "headers": {
    "host": "127.0.0.1:8080"
  },
  "body": null,
  "context": {
    "routePath": "/hello",
    "resourcePaths": [],
    "storagePath": "."
  }
}
```

`url` には名前が残っていますが、`context.routePath` は `/hello` だけです。挨拶に使う名前は前者から、現在のページを示すメニューの強調表示には後者から情報を得られます。

今回はGETで本文がないため、`body` は `null` です。本文がある場合は、そのバイト列をBase64で表した文字列が入ります。

ページが処理を終えると、今度は標準出力にJSONを1つ書き出します。ここでは説明のため、HTMLを見出しだけにしました。

```json
{
  "status": 200,
  "headers": {
    "Content-Type": "text/html; charset=utf-8"
  },
  "body": "<h1>こんにちは、Kazさん！</h1>"
}
```

サーバーは `status` と `headers` をHTTPのステータスとヘッダーに使い、`body` の文字列をそのまま本文として返します。ブラウザの「ページのソースを表示」で見えるのは、このHTMLです。

### ここだけPythonにしたら？

この仕組みを確かめるため、挨拶の部分だけをPython 3で書いてみます。通常のSwiftページでは `SwiftletMain` が引き受けていた入出力を、今度は自分で書きます。

```python
#!/usr/bin/env python3
import html
import json
import sys
from urllib.parse import parse_qs, urlsplit

request = json.load(sys.stdin)
query = parse_qs(urlsplit(request["url"]).query)
name = query.get("name", [""])[-1]
greeting = f"こんにちは、{html.escape(name)}さん！" if name else "こんにちは！"

json.dump({
    "status": 200,
    "headers": {"Content-Type": "text/html; charset=utf-8"},
    "body": f"<h1>{greeting}</h1>"
}, sys.stdout)
```

試すには、上のリクエストを `request.json`、コードを `hello.py` として作業用の空のフォルダに保存し、`python3 hello.py < request.json` を実行します。ターミナルでは「こ」が `\u3053` のように表示されますが、JSONとして読み取ると同じ文字になります。

標準出力には応答のJSONだけを書き、デバッグ用のメッセージは標準エラー出力に送ります。ここではHTMLに名前を埋め込む前に、Python側でエスケープしています。

この例はサーバーとページの間の約束事を示すものです。`swiftlets build` が自動で扱うのはSwiftのページです。別の言語で書いたプログラムをサーバーから呼ぶには、実行可能なファイルと対応する `.webbin` を別途用意し、実行環境も揃える必要があります。

実際にmacOS上でテスト用のサイトを別に用意し、このスクリプトに実行権限を付けて `bin/hello` に置き、`web/hello.webbin` も用意しました。Swiftletsサーバーに `/hello?name=Kaz` をリクエストすると、HTTP 200で `<h1>こんにちは、Kazさん！</h1>` が返ってきました。

### 1つのサーバーで、ページごとに言語を変えられる？

たとえば、トップページはSwiftで書き、挨拶のページだけをPythonに置き換えるとします。サーバーはURLに対応するプログラムを1つ選びます。どの言語で書かれていても、標準入力からリクエストのJSONを受け取り、標準出力に応答のJSONを返すという約束は同じです。

この約束に沿えば、C++などでもページを作れます。では、なぜSwiftなのか。ここで、冒頭の「SwiftUIのような書き方で、WebサイトもSwiftで作れたら」という話に戻ります。

SwiftUIで `VStack { Text("新着記事") }` と書くように、Swiftletsでは `Main { H1("新着記事") }` と書けます。これでブラウザに届くのは `<main><h1>新着記事</h1></main>` です。

似ているのは、入れ子で構造を表すSwiftの書き方です。`VStack` は要素を縦に並べますが、`Main` はページの主要な内容を示すHTML要素です。SwiftletsがSwiftUIの画面を描画するわけではありません。

同じようなDSLはほかの言語でも作れます。Swiftletsの狙いは、SwiftUIに慣れた人が、なじみのある書き方でHTMLを組み立て、いつものSwiftの `if` や `for` を使えるようにすることです。

```mermaid
flowchart LR
    S["Swiftlets<br/>サーバー"] -->|"/"| W["Swift<br/>bin/index"]
    S -->|"/hello"| P["Python<br/>bin/hello"]
    S -.->|"/chart"| C["C++<br/>bin/chart"]
    S -.->|"/search"| R["Rust<br/>bin/search"]
```

実線のSwiftとPythonは、それぞれ別のテストサイトで動作を確認しました。点線のC++とRustは、同じ入出力を実装した場合の例です。4つのプログラムが同時に起動するわけではありません。

### HTMLを書く感覚で、Swiftの for 文を使う

冒頭の「新着記事」の例に戻ってみましょう。先ほどの `HomePage` の `body` を次のように書き換えて、2件の記事へのリンクを並べてみます。

この例ではメニューと名前の入力フォームが一時的に消えます。**書き換える前に**、元の `src/index.swift` をサイトの外にコピーしておいてください。

```swift
var body: some HTMLElement {
    let articles = [
        (title: "はじめてのSwiftlets", url: "/articles/first"),
        (title: "共通メニューを作る", url: "/articles/menu")
    ]

    Main {
        H1("新着記事")
        for article in articles {
            P {
                A(href: article.url, article.title)
            }
        }
    }
}
```

`Greetings` で `../tools/swiftlets build` を実行し、トップページを再読み込みすると、次のHTMLが出力されます。読みやすいように改行とインデントを加えています。リンク先のページはこの例では作っていません。

```html
<main>
    <h1>新着記事</h1>
    <p>
        <a href="/articles/first">はじめてのSwiftlets</a>
    </p>
    <p>
        <a href="/articles/menu">共通メニューを作る</a>
    </p>
</main>
```

Swiftのコードと見比べると、`Main` の中の `H1` はそのまま `<main>` の中の `<h1>` に対応しています。`for` 文の中に一度だけ書いた `P` と `A` は、記事の数だけ繰り返し出力されます。

このように、HTMLの入れ子をそのまま表せるDSLを作れるのが、先ほど紹介したSwiftのResult Builderです。ページの構造はHTMLを読む感覚で追いかけられて、記事を繰り返し表示するところには、いつものSwiftの `for` 文が使えます。

確認できたら、コピーしておいたファイルを `src/index.swift` に戻し、もう一度 `../tools/swiftlets build` を実行します。トップページを再読み込みして、メニューと名前の入力フォームが戻ったことを確認してください。

### CSSの配信と、データの保存

ブラウザが `/site.css` を要求すると、サーバーは `web/` にあるファイルをそのまま返します。ここではページ用のプロセスは起動しません。

ページの実行が終われば、その中で作った変数も消えます。翌日のアクセスでも必要なデータは、ファイルやデータベースなどに保存する必要があります。

## Linuxに持っていくには

静的サイトのように `web/` だけをコピーすると、肝心の実行ファイルがありません。ここでは、手元のサイトを非公開のLinux環境で動かすところまで試します。

1. Linux側にSwiftとGitを用意し、最初のコマンドの先頭4行をLinux側の作業用ディレクトリで実行します。これで同じ版のCLIが入ります。
2. 新しく `Greetings/` を用意し、手元から `src/` と `web/site.css` をディレクトリ構成ごとコピーします。`bin/`、`.build/`、生成された `.webbin` はコピーしません。
3. Linux側の作業用ディレクトリから次のコマンドを実行します。実行先でビルドすると、OSやCPUに合った実行ファイルができます。

```sh
cd Greetings
swiftlets build --release
swiftlets serve --host 127.0.0.1 --port 8080
```

同じLinux環境の別のターミナルから、動的なページと静的ファイルを1つずつ確認します。

```sh
curl -fsS 'http://127.0.0.1:8080/hello?name=Kaz'
curl -fsS 'http://127.0.0.1:8080/site.css'
```

挨拶を含むHTMLと、CSSの内容が返れば確認完了です。実行ユーザーには、ページの実行権限と、サイト内に作業用の `var/` ディレクトリを作成する権限が必要です。確認が済んだらCtrl+Cで停止します。

ここまでの手順はローカル接続に限定しています。**インターネットへの公開は保留中です。** 本番環境での負荷検証と、デプロイや切り戻しの手順の確認が残っています。

### 公開する場合の構成例

将来、このサイトを公開するとしたら、リバースプロキシをどこに置くのでしょうか。下の図は、同じLinuxホスト上でnginxとSwiftletsを動かす構成案です。矢印はリクエストの流れを示します。

```mermaid
flowchart TD
    B["ブラウザ"]
    subgraph Host["Linuxホスト（構成案・未検証）"]
        N["nginx"] -->|"HTTP · 127.0.0.1:8080"| S["Swiftletsサーバー"]
        S -->|"/hello"| H["bin/hello"]
        S -->|"/site.css"| F["web/site.css"]
    end
    B -->|"HTTPS · 443"| N
```

先ほどの `curl` は、図の中央にあるSwiftletsサーバーに直接アクセスしました。この構成では、ブラウザからのHTTPS接続をnginxが受け、同じホスト内のSwiftletsサーバーにリクエストを転送します。

`/hello` ならSwiftletsが `bin/hello` を起動します。`/site.css` ならファイルを読み取るだけです。どちらの応答もnginxを経由してブラウザに戻ります。先ほどの手順ではnginxの設定やHTTPSの動作確認は行っていません。

## どんなサイトで使うか

内容が変わらない静的なページなら、HTMLファイルをそのまま配信するほうが軽く済みます。一方、大量のアクセスを処理したり、チャットの接続を長時間維持したりする用途では、リクエストごとにプロセスを起動するコストが気になります。

まず試したいのは、個人サイトや技術ブログのように、1ページずつ増やしていくサイトです。たとえば、最初の記事は `src/articles/first.swift` に置く。記事が増えたら、記事専用のレイアウトを作る。そんなふうに、サイトが育つにつれてフォルダの中身も少しずつ増えていきます。

さて、冒頭で例に挙げた「このサイトについて」を追加するには、どこに何を書けばいいでしょうか。`src/about/index.swift` を1枚作り、共通メニューに `/about/` へのリンクを1つ足す。Swiftletsで目指しているのは、そのくらい手軽にWebサイトを作れることです。

---

## ソースコードと動作環境

**[GitHub · codelynx/swiftlets](https://github.com/codelynx/swiftlets)** · [この記事で使った版（`f07f675`）](https://github.com/codelynx/swiftlets/tree/f07f6757e332c962914f5a1f4ff8c77b7023f85d)

手元で試すには Swift 6 以降と Git が必要です。以下の環境で、記事と同じ版の [Swiftlets の自動テスト](https://github.com/codelynx/swiftlets/actions/runs/53101075908) がすべて通りました。

- macOS 15.8.3 (arm64) · Swift 6.1.2
- Ubuntu 24.04.5 (x86_64) · Swift 6.4.3
