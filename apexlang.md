# Oracle APEXlang ハンズオン

![ハンズオンの全体像。PCにJava・SQLcl・2つのスキルを用意し、ウォレットで演習用DBに接続して、APEXにアプリを配置しブラウザーで開く](images/apexlang-setup/overview.png)

AIエージェントとAPEXlangで販売店別の部数一覧を作ります。ブラウザーで確認したら、見た目を変えて同じアプリに反映します。

## 事前準備｜PCに用意するもの

| 用意するもの | 準備できた目安 |
| --- | --- |
| Java | 手元で使うJavaが **17または21**。 |
| SQLcl | **APEX 26.2を使う回は26.3.0以上**。別のAPEXリリースを使う回は講師の指定に従います。 |
| AIエージェントと2つのスキル | 手元のPCでコマンドを実行でき、作業用フォルダと `apex`、`db` の両方のスキルを参照できる。 |

JavaとSQLclは、普段使っているパッケージ管理ツールなどで用意してください。導入済みの方は、バージョンとスキルの読み込みを確認すれば準備完了です。[SQLcl 26.3のJava要件](https://docs.oracle.com/en/database/oracle/sql-developer-command-line/26.3/sqcug/working-sqlcl.html)・[APEX 26.2のSQLcl要件](https://docs.oracle.com/en/database/oracle/apex/26.2/htmig/apex-installation-requirements.html)

### 準備完了の確認

作業用フォルダを開き、当日使うAIエージェントから順に確認します。画面例では、済んだ項目から下の欄が「確認済み」に変わります。

#### Javaを確認する

`java -version` でJava 17または21が表示されれば、この項目は完了です。JavaはSQLclの実行に使います。

![端末で java -version を実行。Java 21の表示例。Javaが確認済み](images/apexlang-setup/java.png)

#### SQLclを確認する

`sql -version` で指定のSQLclバージョンが表示されれば完了です。導入方法によって実行名が `sqlcl` の場合は `sqlcl -version` を使います。コマンドが見つからなければ、実行ファイルのフルパスを指定してください。

![端末で sql -version を実行。SQLcl 26.3.0の表示例。JavaとSQLclが確認済み](images/apexlang-setup/sqlcl.png)

#### APEXスキルを確認する

未導入なら、AIエージェントに次の一文を貼ります。講師指定のAPEXリリースは実際の値に置き換えてください。

> https://github.com/oracle/skills の `apex` と `db` を、このエージェントで使えるように導入して。APEXは〈講師指定のリリース〉です。導入できたら、対応するAPEXlangの資料とDBのSQLcl接続ガイドを読めることを確認して。

AIエージェントが `apex` スキルを参照し、指定のAPEXリリース向けのAPEXlang資料を読めることを確認します。画面例はAPEX 26.2向けです。

![AIエージェントが apex スキルと26.2向けの一覧ページ定義を参照した応答例。APEXスキルまで確認済み](images/apexlang-setup/apex-skill.png)

#### DBスキルを確認する

AIエージェントが `db` スキルを参照し、SQLclの起動や接続の手順を読めれば、PCの事前準備は完了です。

![AIエージェントが db スキルでSQLclのウォレット接続手順を参照した応答例。PC側の4項目が確認済み](images/apexlang-setup/db-skill.png)

![PC準備の完了。JavaとSQLclが起動し、APEXとDBの両スキルが参照できた。次は演習用DBへの接続](images/apexlang-setup/pc-ready.png)

## 当日の接続｜ウォレットZIPを受け取ったら

ウォレット接続を使う回は、講師から受け取ったZIPを、手元のPCの共有されていないフォルダに保存します。SQLclはZIPをそのまま使うので展開は不要です。接続を使う間はZIPを同じ場所に置き、講師から案内された **TNS名、DBユーザー名、保存する接続名** を用意します。TNS名はウォレットに含まれる接続先の名前です。

| 画面 | 入力する情報 |
| --- | --- |
| SQLclのパスワード入力欄 | **DBパスワード**。接続を保存するときに本人が入力します。 |
| ブラウザーのアプリログイン画面 | **アプリ実行用ユーザー名とパスワード**。アプリを配置した後に使います。 |

### AIエージェントに貼る接続プロンプト

`〈 〉` を自分用の値で埋め、手元のPCで動くAIエージェントに貼ります。**DBパスワードはプロンプトに入れず、SQLclの入力欄に自分で入力します。**

```text
手元のPCでSQLclを起動し、次の設定で演習用DBに接続して。
ウォレットZIPのフルパス 〈ZIPのフルパス〉
TNS名 〈TNS名〉 / DBユーザー名 〈DBユーザー名〉 / 保存する接続名 〈接続名〉

私が入力できる端末で sql -noupdates /nolog を起動し、CONNMGR LIST で接続名が未使用なら次を実行して。実行名が sqlcl の環境では、起動・再接続の sql を sqlcl に読み替えて。
CONNECT -save 〈接続名〉 -savepwd -cloudconfig "〈ZIPのフルパス〉" 〈DBユーザー名〉@〈TNS名〉
パスワード欄が出たら私に知らせて。DBパスワードは私が端末で入力する。チャットでは聞かないで。私が操作できる端末を開けない場合は、私が貼るコマンドだけ表示して。

保存後はSQLclを終了し、sql -noupdates -L -name 〈接続名〉 で再接続して。SELECT USER FROM DUAL; の結果が指定のDBユーザーと一致するか確認してから切断して。既存の同名接続の上書きやDBの変更はせず、不一致や接続エラーは報告して止めて。
```

### SQLclでパスワードを入力する

SQLclの対話端末に `Password?` が出たら、本人用のDBパスワードを入力してEnterを押します。

![ウォレットとTNS名を指定した直後のSQLcl。端末の Password? に本人がDBパスワードを入力する例](images/apexlang-setup/wallet-password.png)

### 保存した接続名で再接続を確認する

**接続の完了条件**は、新しいSQLclで保存済み接続名を使って再接続でき、パスワードの再入力なしで自分のDBユーザー名が返ることです。以降の演習では同じ接続名を使います。[SQLclの接続と保存済み接続](https://docs.oracle.com/en/database/oracle/sql-developer-command-line/26.3/sqcug/connecting-database.html)

![新しいSQLclで保存した接続名を使い、SELECT USERで自分のDBユーザー名が返った例。全項目が確認済み](images/apexlang-setup/wallet-connected.png)

![演習用DBへの接続が完了。保存済み接続名で再接続でき、自分のDBユーザー名が返った。次は一覧の作成と配置](images/apexlang-setup/adb-ready.png)

## 1. 一覧を作って配置する

![作業フォルダにAPEXlangソースを生成し、SQLclで検証してからImport。自分のワークスペースに登録したアプリをブラウザーで開く流れ](images/apexlang-setup/first-import.png)

AIエージェントが作業フォルダにアプリの定義を書きます。SQLclの `apex validate` でその定義を検証し、成功したら `apex import` で自分のワークスペースにアプリを登録します。**Importが成功して初めて、ブラウザーで開けるアプリになります。**

講師から案内された値を `〈 〉` に入れて、AIエージェントに貼ります。講師から入力済みの文面を受け取った場合は、そのまま貼ってください。

```text
APEX・DBスキルとSQLclの保存済み接続「〈接続名〉」を使って、APEXlangで販売店別の部数一覧を1ページ作って。対象月で絞り込み、店名・地域・販売部数を表示して。参照する販売ビューと列は「〈スキーマ付きビュー名と列名〉」。ログインにはOracle APEX Accountsを使って。

配置先は「〈APEXリリース、DBユーザー、解析スキーマ、ワークスペース、アプリID、別名〉」。接続先と配置先を照合し、SQLclで検証して。検証が成功したら、割り当て済みの空きIDにImportし、実行URLを教えて。
```

表示されたURLを開き、アプリ実行用ユーザーでログインします。**対象月を変えて一覧が切り替われば、最初の配置は完了です。**

## 2. 見た目を変えて再配置する

![同じソースの見た目を編集し、検証後に同じワークスペース・アプリIDへImportし直し、同じURLを更新する流れ](images/apexlang-setup/reimport.png)

AIエージェントが手元にあるソースを修正します。検証が通ったら、同じワークスペース・アプリID・別名を指定してもう一度Importし、登録済みのアプリに変更を反映します。

プロンプト1と同じ作業フォルダ・チャットで続けます。

```text
今作った一覧に、色のあるヘッダー、読みやすい余白、販売部数の強調を加えて。データ・月の切り替え・ログイン設定はそのまま。検証が通ったら同じワークスペース・アプリID・別名で再配置して。
```

再配置後に同じURLを更新します。**同じ対象月・同じ販売部数で、見た目が変われば完了です。**

![ブラウザー上の表示例。変更前後でURL・対象月・販売部数は同じ。変更後はヘッダーと部数が強調されている](images/apexlang-setup/app-before-after.png)

途中で止まった場合は、ソース生成・検証・Import・ブラウザー表示のどこで止まったかと、エラーを講師に伝えてください。
