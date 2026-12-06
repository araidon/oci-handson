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
- 個別案内には、本人の接続名、APEXリリース、DBユーザー、解析スキーマ、ワークスペース、アプリID、別名、スキーマ付きビュー名と列を入れます。プロンプト1に値を入れて渡すと、当日は貼り付けて進められます。
- DBパスワードと、ブラウザーで使うアプリ実行用ユーザー名・パスワードは、用途を添えて本人に個別に伝えます。ウォレット接続を使う回は、対象DBのウォレットZIPも本人に渡します。
- 講師用の枠で、SQLclからの接続・検証・配置、ブラウザーでのログイン、対象月の切り替え、同じURLへの再配置まで通しておきます。

[Oracle公式ドキュメント — SQLclでAPEXlangを検証・配置する](https://docs.oracle.com/en/database/oracle/apex/26.2/apxdc/using-sqlcl-apexlang.html)
