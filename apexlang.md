# Oracle APEXlang ハンズオン

![PCの作業フォルダにAPEXlangソースを置き、SQLclで演習用ADBのワークスペースにアプリを配置する構成。ブラウザーでアプリを開き、アプリはデータスキーマの共有ビューを読む。元テーブルへの参照は構成例](images/apexlang-setup/overview.png)

この演習では、Autonomous Database（ADB）にあるOracle APEXに販売店別の部数一覧を作ります。アプリは自分のワークスペースに置かれ、販売データは共有ビューから読みます。ブラウザーで一覧を確認してから、見た目を変えて同じアプリに反映します。

## 事前準備｜PCに用意するもの

バージョン要件は**2026年12月6日時点**です。

| 用意するもの | 準備できた目安 |
| --- | --- |
| Java | 手元で使うJavaが **17または21**。 |
| SQLcl（APEX 26.1の回） | **26.1.2以上**。 |
| SQLcl（APEX 26.2の回） | **26.3.0以上**。 |
| AIエージェントと2つのスキル | 手元のPCでコマンドを実行でき、作業用フォルダと `apex`、`db` の両方のスキルを参照できる。 |

JavaとSQLclは、普段使っているパッケージ管理ツールなどで用意してください。導入済みの方は、バージョンとスキルの読み込みを確認すれば準備完了です。[SQLcl 26.3のJava要件](https://docs.oracle.com/en/database/oracle/sql-developer-command-line/26.3/sqcug/working-sqlcl.html)・[APEX 26.1の案内](https://www.oracle.com/apex/ai-application-generator/)・[APEX 26.2のSQLcl要件](https://docs.oracle.com/en/database/oracle/apex/26.2/htmig/apex-installation-requirements.html)

### 最初に作業フォルダを作って開く

1. 準備済みの演習フォルダがあれば、そのフォルダを使います。まだ用意していない場合は、自分のPCに `apexlang-handson` などの空フォルダを作ります。
2. 手元のファイルと端末を使えるAIエージェントを起動します。「フォルダを開く」や「プロジェクトを作成」から、作ったフォルダを作業先に選びます。実行先を選べる場合は「ローカル」を選びます。
3. そのフォルダを開いた状態で、AIエージェントのチャットを始めます。接続とアプリ作成は、このフォルダとチャットで続けます。生成したAPEXlangのファイルは、このフォルダ内に保存されます。

### 準備完了の確認

開いた作業フォルダで、AIエージェントから順に確認します。画面例では、済んだ項目から下の欄が「確認済み」に変わります。

#### Javaを確認する

Java 17または21が表示されれば完了です。JavaはSQLclの実行に使います。

```bash
java -version
```

![端末で java -version を実行。Java 21の表示例。Javaが確認済み](images/apexlang-setup/java.png)

#### SQLclを確認する

指定のSQLclバージョンが表示されれば完了です。

```bash
sql -version
```

実行名が `sqlcl` の場合はこちらを使います。どちらも見つからなければ、実行ファイルのフルパスを指定してください。

```bash
sqlcl -version
```

![端末で sql -version を実行。SQLcl 26.3.0の表示例。JavaとSQLclが確認済み](images/apexlang-setup/sqlcl.png)

#### APEXスキルを確認する

未導入なら、AIエージェントに次の一文を貼ります。

> https://github.com/oracle/skills の `apex` と `db` を導入して。APEXlangの資料とSQLclの接続ガイドを読めることを確認して。

画面例はAPEX 26.2向けです。演習で使うAPEXの版は、当日に講師が案内します。

![AIエージェントが apex スキルと26.2向けの一覧ページ定義を参照した応答例。APEXスキルまで確認済み](images/apexlang-setup/apex-skill.png)

#### DBスキルを確認する

AIエージェントが `db` スキルを参照し、SQLclの起動や接続の手順を読めれば、PCの事前準備は完了です。

![AIエージェントが db スキルでSQLclのウォレット接続手順を参照した応答例。PC側の4項目が確認済み](images/apexlang-setup/db-skill.png)

![PC準備の完了。JavaとSQLclが起動し、APEXとDBの両スキルが参照できた。次は演習用DBへの接続](images/apexlang-setup/pc-ready.png)

## 当日の接続｜ウォレットZIPを受け取ったら

> [!IMPORTANT]
> **最初に、AIエージェントが演習用フォルダを開いているか確認してください。** あらかじめ準備したフォルダがある方は、そのフォルダを開きます。

1. 講師から受け取ったウォレットZIPを、手元のPCの共有されていないフォルダに保存します。SQLclはZIPをそのまま使うので展開は不要です。演習中はZIPを同じ場所に置いてください。
2. 講師から届いた**自分用の接続プロンプト**を、そのままAIエージェントに貼ります。ZIPの場所を聞かれたら、保存した場所を伝えます。接続プロンプトで、AIエージェントが作業フォルダを先に確認します。接続先とアプリの設定は講師の文面に入っています。
3. AIエージェントが接続を始めたら、SQLclの画面で**自分のDBパスワード**を入力します。

| 画面 | 入力する情報 |
| --- | --- |
| SQLclのパスワード入力欄 | 講師から個別に案内された **DBパスワード** |
| ブラウザーのアプリログイン画面 | 講師から個別に案内された **アプリ実行用ユーザー名とパスワード** |

### SQLclでパスワードを入力する

SQLclの対話端末に `Password?` が出たら、本人用のDBパスワードを入力してEnterを押します。

![ウォレットとTNS名を指定した直後のSQLcl。端末の Password? に本人がDBパスワードを入力する例](images/apexlang-setup/wallet-password.png)

### 演習用DBへの接続を確認する

AIエージェントが再接続を試し、自分のDBユーザー名が返れば接続は完了です。接続名は次の操作で自動的に再利用されます。**同じチャットと作業フォルダ**で演習へ進みます。

![新しいSQLclで保存した接続名を使い、SELECT USERで自分のDBユーザー名が返った例。全項目が確認済み](images/apexlang-setup/wallet-connected.png)

![演習用DBへの接続が完了。保存済み接続名で再接続でき、自分のDBユーザー名が返った。次は一覧の作成と配置](images/apexlang-setup/adb-ready.png)

---

## 演習｜アプリを作る

### 1. 作業フォルダ（プロジェクト）を開く

AIエージェントで**DB接続を確認したときと同じ演習用フォルダ**を開き、同じチャットで続けます。すでに開いていれば、そのまま進みます。ここにAPEXlangのファイルが保存されます。

![PCの作業フォルダからSQLclで自分のAPEXワークスペースにアプリを配置する全体図。アプリは共有ビューを読み、ブラウザーで実行URLを開く](images/apexlang-setup/overview.png)

### 2. 一覧を作って配置する

![作業フォルダにAPEXlangソースを生成し、SQLclで検証してからImport。自分のワークスペースに登録したアプリをブラウザーで開く流れ](images/apexlang-setup/first-import.png)

AIエージェントが作業フォルダにアプリの定義を書きます。SQLclの `apex validate` でその定義を検証し、成功したら `apex import` で自分のワークスペースにアプリを登録します。**Importが成功して初めて、ブラウザーで開けるアプリになります。**

作業フォルダを開いたまま、接続を確認したチャットにそのまま貼ります。

```text
この演習の接続と割り当てを使って、対象月を選べる販売店別の部数一覧をAPEXlangで作って。店名・地域・販売部数を表示して。一覧ページはログイン必須にして、認証はOracle APEX Accountsを使って。検証が通ったら自分の空きIDに配置し、実行URLを教えて。
```

表示されたURLを開き、アプリ実行用ユーザーでログインします。**対象月を変えて一覧が切り替われば、最初の配置は完了です。**

### 3. 見た目を変えて再配置する

![編集時の全体図。PCの同じ作業フォルダのソースを編集して、同じADBのワークスペースにある同じアプリにImportする。ブラウザーでは同じ実行URLを更新する](images/apexlang-setup/edit-overview.png)

![同じソースの見た目を編集し、検証後に同じワークスペース・アプリIDへImportし直し、同じURLを更新する流れ](images/apexlang-setup/reimport.png)

AIエージェントが手元にあるソースを修正します。検証が通ったら、同じワークスペース・アプリID・別名を指定してもう一度Importし、登録済みのアプリに変更を反映します。

一覧を作ったときと同じ作業フォルダとチャットで続けます。

```text
今作った一覧に、色のあるヘッダー、読みやすい余白、販売部数の強調を加えて。データ・月の切り替え・ログイン設定はそのまま。検証が通ったら同じワークスペース・アプリID・別名で再配置して。
```

再配置後に同じURLを更新します。**同じ対象月・同じ販売部数で、見た目が変われば完了です。**

![ブラウザー上の表示例。変更前後でURL・対象月・販売部数は同じ。変更後はヘッダーと部数が強調されている](images/apexlang-setup/app-before-after.png)

途中で止まった場合は、ソース生成・検証・Import・ブラウザー表示のどこで止まったかと、エラーを講師に伝えてください。

[図中のADB・APEXアイコンの出典（Oracle OCI Architecture Diagram Toolkit）](https://docs.oracle.com/en-us/iaas/Content/General/Reference/graphicsfordiagrams.htm)
