# Oracle APEXlang ハンズオン 講師ガイド

[参加者ガイド](apexlang.md)の演習で使う接続先と販売ビューを用意します。参加者は、一覧を新規配置し、見た目を変更して同じアプリに再配置します。

## 1. 演習環境と参加者の割り当てを用意する

1. APEXのリリースを確認し、対応するSQLclとAPEX・DBスキルで接続・検証できることを確認します。
2. 参加者ごとに、SQLclで接続するDBユーザーと、そのスキーマを解析スキーマとして使うAPEXワークスペースを用意します。DBユーザーには `CREATE SESSION` が必要です。ワークスペース作成後に、スキーマの割り当てを確認します。
3. 各ワークスペースに、ブラウザーで使うアプリ実行用ユーザーを作成します。アプリはOracle APEX Accounts認証を使います。新規配置に使うアプリIDはAPEXインスタンス全体、別名は対象ワークスペース内で空きを確認します。

## 2. 架空の販売データを作る

[販売データ作成SQL](apexlang-sales.sql)は、架空の6店舗・24か月分（144行）を返す読み取り専用ビュー `LAB_SALES_V` を作ります。

1. 演習用DBに、参加者の解析スキーマとは別のデータ所有スキーマを用意します。ビューが未作成の状態で、`CREATE VIEW` 権限のあるデータ所有者として接続します。
2. SQLclでSQLファイルを保存したフォルダに移動してから、次を実行します。Database Actionsを使う場合は、SQLファイルの内容をSQLワークシートに貼り付け、スクリプトとして実行します。

   ```sql
   @apexlang-sales.sql
   ```

3. 作成後、データ所有者から、参加者の解析スキーマごとに `SELECT` を直接付与します。`PARTICIPANT_SCHEMA` は割り当てたスキーマ名に置き換えます。

   ```sql
   GRANT SELECT ON LAB_SALES_V TO PARTICIPANT_SCHEMA;
   ```

4. 参加者のDBユーザーで接続して次を実行し、`24` か月・`6` 店舗・`144` 行が返ることを確認します。`LAB_DATA` は実際のデータ所有スキーマ名に置き換えます。

   ```sql
   SELECT COUNT(DISTINCT sales_month) AS months,
          COUNT(DISTINCT store_id) AS stores,
          COUNT(*) AS sales_rows
     FROM LAB_DATA.LAB_SALES_V;
   ```

最初の一覧で使う列は、`SALES_MONTH`（対象月、月初の `DATE`）、`STORE_NAME`（店名）、`REGION`（地域）、`SALES_COPIES`（販売部数）です。データの期間は2024年1月から2025年12月までです。アプリの対象月の初期値には、ビューの最新月を使います。

## 3. 参加者に案内する

- 共通案内では[参加者ガイド](apexlang.md)を案内します。
- 下の接続プロンプトを講師が1人分ずつ記入し、テキストで本人に渡します。参加者はこの文面を貼って接続し、同じチャットで参加者ガイドの演習プロンプトを使います。
- DBパスワードと、ブラウザーで使うアプリ実行用ユーザー名・パスワードは、用途を添えて本人に個別に伝えます。ウォレット接続を使う回は、対象DBのウォレットZIPも本人に渡します。
- 講師用の枠で、SQLclからの接続・検証・配置、ブラウザーでのログイン、対象月の切り替え、同じURLへの再配置まで通しておきます。

### 講師が記入する接続プロンプト

`〈 〉` を埋めてから本人に渡します。販売ビューにはスキーマ付きの名前と、対象月・店名・地域・販売部数に対応する列名を入れます。接続名は下の指示でAIエージェントが決めます。

```text
TNS名 = 〈ウォレットの接続先〉
DBユーザー・解析スキーマ = 〈DBユーザー名・スキーマ名〉
APEXリリース = 〈リリース〉
ワークスペース = 〈ワークスペース名〉
アプリID・別名 = 〈空き確認済みのID・別名〉
販売ビューと列 = 〈スキーマ付きビュー名と対応する列〉

まず私にウォレットZIPの保存場所を聞いて。手元の対話端末でSQLclを /nolog で起動し、接続名を apexlab- に上のアプリIDを続けた名前にして、CONNECT の -save、-savepwd、-cloudconfig で保存して。DBパスワードは私が端末に入力するので、チャットでは聞かないで。対話端末を開けなければ、私が実行するコマンドを表示して。

同名の接続は設定が一致する場合だけ再利用し、上書きはしないで。新しいSQLclから保存した接続名で再接続して、SELECT USER FROM DUAL; と apex version で割り当てと一致するか確認して。不一致や接続エラーがあれば止めて。確認できたら切断し、この接続と割り当てを次の指示で使って。アプリはまだ作らないで。
```

[SQLclの接続と保存済み接続](https://docs.oracle.com/en/database/oracle/sql-developer-command-line/26.3/sqcug/connecting-database.html)

[Oracle公式ドキュメント — SQLclでAPEXlangを検証・配置する](https://docs.oracle.com/en/database/oracle/apex/26.2/apxdc/using-sqlcl-apexlang.html)
