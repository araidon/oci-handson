# Oracle APEXlang ハンズオン｜申請ポータルの設定担当者ガイド

演習用のAutonomous AI Database（ADB）に申請ポータルを配置し、操作担当者がSQLclで同じアプリを更新できるようにします。演習は**1ワークスペース・1解析スキーマ・1アプリ**で進めます。操作するのは担当者1名です。

[参加者用の手順](apexlang-portal.md)

## 1. 対象と引き渡す情報を決める

| 項目 | 設定担当者が確認すること |
| --- | --- |
| 対象ADB | 組織で利用が承認された演習用ADBと、操作PCからの接続経路 |
| ワークスペース・解析スキーマ | APEXのワークスペースに演習用のDBユーザーを割り当てる。例は `TRAINING_WS` と `TRAINING_SCHEMA` |
| アプリID・別名 | 初回配置なら空きIDと空き別名。例は `9100` と `training-portal`。実習で更新するのは同じアプリ |
| 操作担当者の権限 | SQLclでの演習用DBユーザー、App Builderで対象を確認する開発者アカウント、アプリの実行用アカウント |
| 演習キット | 配布用ZIPに `apex-26.1/`、`apex-26.2/`、`seed.sql` が入っていること |
| GitHub | 組織内の**非公開**リポジトリ。初回プッシュ用に空で用意するか、対象のAPEX版の教材を `main` に登録する。作業ブランチのプッシュとPR作成権限も確認する |

[共通ガイドの設定全体図](apexlang-instructor.md#設定の全体図)

## 2. ADBへの接続とAPEXのアカウントを用意する

1. **OCIコンソール → 対象ADB → Launch APEX** を開きます。操作担当者のPCと回線で、APEXのURLとDB接続先の両方へ到達できることを確認します。接続方式は環境のTLS・mTLS設定に合わせます。
2. APEXインスタンスを設定できる担当者が **Administration Services → Create Workspace** を開きます。演習用の既存スキーマを使う場合は **Existing Schema** を選択します。新設する場合は組織の手順で演習専用スキーマを用意します。
3. **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** で、対象のワークスペースと演習用スキーマの組み合わせを確認します。

   ![ワークスペースに解析スキーマを割り当てた状態の例。設定時は自分の演習用ワークスペースと解析スキーマの組み合わせを確認する](images/apexlang-setup/admin-workspace-schema.png)

4. App Builderで作業する担当者に演習用の開発者アカウントを用意します。アプリ実行用のアカウントは **Workspace Administration → Manage Users and Groups → Create User** で登録します。実行だけを行うアカウントの開発者・管理者権限はオフにします。教材は **Oracle APEX Accounts** でサインインします。

   ![実行用ユーザーの登録例。管理者ユーザーと開発者ユーザーを両方「いいえ」にすると、実行用のEnd Userになる](images/apexlang-setup/admin-runtime-user-ready.png)

図のワークスペース名とユーザー名は例です。SQLclの**DBユーザー**とブラウザーの**APEXユーザー**は用途が異なります。アプリ実行用アカウントが対象ワークスペースで使用できることを確かめます。

[共通ガイド｜ワークスペースと解析スキーマ](apexlang-instructor.md#2-apexワークスペースと解析スキーマを用意する) · [共通ガイド｜実行用ユーザー](apexlang-instructor.md#3-apexの実行用ユーザーを登録する)

## 3. 操作PCから演習用スキーマへ接続する

1. 実習で渡すADBの接続情報を、操作PCから確認します。mTLSの場合はウォレットZIPを作業フォルダの外に置きます。次は入力例です。ウォレットのパス、DBユーザー、TNS名を対象の値に置き換えます。

```text
sql /nolog
```

```sql
set cloudconfig /path/to/wallet.zip
connect TRAINING_SCHEMA@TRAINING_TNS
```

TLS接続の環境では、管理者が確認した接続文字列を使います。[共通ガイド｜SQLcl接続の確認](apexlang-instructor.md#5-sqlclで対象adbとビューを確認する)

2. SQLclで聞かれたらDBパスワードを本人が入力します。接続後にDB名、ログインしたユーザー、現在のスキーマ、APEXの版を確認します。

```sql
select sys_context('USERENV', 'DB_NAME') as db_name,
       user as db_user,
       sys_context('USERENV', 'CURRENT_SCHEMA') as current_schema
  from dual;
select version_no from apex_release;
```

`DB_USER` と `CURRENT_SCHEMA` が演習用の解析スキーマに一致すれば次へ進みます。接続できない場合は、接続先・回線・TLS設定・DBユーザーのログイン権限を順に確認します。

## 4. デモデータ4件を用意する

1. 演習キットを展開します。SQLclで `pwd` を実行して現在のフォルダを確認します。`seed.sql` があるフォルダへ `cd` で移動します。
2. 演習用DBと解析スキーマの一致を確認し、下の引数を実際のスキーマ名に置き換えます。`seed.sql` は演習テーブルを作り、デモデータを登録するためのスクリプトです。演習用のスキーマで実行します。

```sql
@seed.sql TRAINING_SCHEMA
```

3. 北支店と西支店が2件ずつ表示されることを確認します。既存の同名表を検出したというエラーが出た場合は、対象を確かめてから別の演習用スキーマを用意します。

## 5. 変更前のアプリを配置して実行する

1. App Builderの版と同じ教材を選びます。APEX 26.1なら `apex-26.1`、26.2なら `apex-26.2` です。SQLclの `cd` で、選んだ教材の `application.apx` があるフォルダへ移動します。
2. 初回配置では、管理画面のアプリ一覧で**アプリIDがインスタンス内で未使用**、**別名がワークスペース内で未使用**であることを確かめます。準備済みの演習アプリを使う場合は、同じワークスペースの対象アプリだと照合し、変更前の画面が開けば配置済みとして次に進みます。
3. 次の値を確認済みの演習用ワークスペース・スキーマ・アプリID・別名に置き換えます。定義検査を先に実行します。

```sql
apex validate -input . -workspace TRAINING_WS
```

4. **Validation successful** が出たら、対象を再確認して取り込みます。

```sql
apex import -input . -workspace TRAINING_WS -schema TRAINING_SCHEMA -id 9100 -alias training-portal
```

5. **Import successful** とアプリIDを確認し、App Builderで対象のアプリを開きます。**Run Application** から実行用APEXアカウントでログインし、**「申請一覧」と4件**の表示を確認します。実行URLを控えて参加者に渡します。

## 6. GitHubと引き渡しを確認する

1. 組織で許可されたGitHubの所有先で演習用リポジトリを作成し、可視性を **Private** にします。操作担当者が初回コミットをプッシュする場合は、作成画面でREADME、`.gitignore`、ライセンスの自動追加を選ばず、空にしておきます。
2. 担当者を割り当て、`main` の初回プッシュ、作業ブランチのプッシュ、PR作成が可能かを確認します。組織のブランチ保護で `main` を直接初期化できない場合は、設定担当者が組織の手順で演習のベース版を準備してから引き渡します。
3. 下の情報を、操作担当者に組織で許可された手段で案内します。ウォレットと資格情報はリポジトリにも手順書にも入れず、個別に案内します。

| お渡しするもの | 操作担当者が確認すること |
| --- | --- |
| 演習キットと対象APEXリリース | どのフォルダを開くか |
| SQLclの接続先、演習用DBユーザー | 自分のPCでログインできるか |
| ワークスペース、解析スキーマ、アプリID・別名 | 定義検査・取り込みで使う対象が合っているか |
| 実行URLと実行用APEXアカウント | 「申請一覧」と4件が表示されるか |
| 非公開の演習用GitHub URL | 正しい所有先を開き、対象APEX版の `main` を使えるか |

[GitHub公式｜ローカルのコードをリポジトリに追加](https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github) · [共通ガイド｜アプリの配置と動作確認](apexlang-instructor.md#6-確認用アプリを検証して配置する)
