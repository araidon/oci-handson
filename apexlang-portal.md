# Oracle APEXlang ハンズオン｜申請ポータル

操作担当者1名が、当日に演習用のADB・APEX・GitHubを準備し、続けて申請ポータルの見出しを変更します。既に準備できている項目は、設定値と動作を確認してから次へ進みます。

[実習環境を準備する](#実習環境を準備する) · [申請ポータルを変更する](#申請ポータルを変更する)

## 実習環境を準備する

演習用ADBに1つのワークスペースと解析スキーマを用意し、変更前のアプリを開きます。ワークスペースの作成やGitHubリポジトリの準備には、組織で許可されたアカウントを使います。

### 1. 操作するPCを準備する

| 用意するもの | 確認すること |
| --- | --- |
| 演習キット（ZIP） | 配布されたZIPを、自分の作業フォルダに展開します。 |
| JavaとSQLcl | ターミナルで `java -version` と `sql -version` を実行します。今回の教材は Java 17または21、SQLcl 26.3.0以上を使います。 |
| Claude CodeとGit | 手元でClaude Codeを開き、Oracleの `apex`・`db` スキルと `git --version` を確認します。 |
| SQLclの接続情報 | 演習用ADBの接続先とDBユーザーを控えます。mTLSの場合はウォレットZIPも使います。 |
| APEXの実行情報 | 既に設定されている場合は、ワークスペース、解析スキーマ、アプリID、別名、実行用APEXアカウントを控えます。 |
| 演習用GitHubリポジトリ | 操作PCで組織のGitHubにサインインできることを確認します。実習用リポジトリは手順7で用意します。 |

接続情報とウォレットはリポジトリの外に置きます。パスワードはSQLclまたはブラウザーの入力欄に本人が入力します。Zoomで共有する場合は、資格情報が見えない状態にしてから操作を再開してください。

[Java・SQLcl・Oracleスキルの準備方法](apexlang.md#事前準備pcに用意するもの)

### 2. 対象環境と設定値を確認する

| 項目 | 確認すること |
| --- | --- |
| 対象ADB | 組織で利用が承認された演習用ADBと、操作PCからの接続経路 |
| ワークスペース・解析スキーマ | APEXのワークスペースに演習用のDBユーザーを割り当てる。例は `TRAINING_WS` と `TRAINING_SCHEMA` |
| アプリID・別名 | 初回配置なら空きIDと空き別名。例は `9100` と `training-portal`。実習で更新するのは同じアプリ |
| 操作担当者の権限 | SQLclでの演習用DBユーザー、App Builderで対象を確認する開発者アカウント、アプリの実行用アカウント |
| 演習キット | 配布用ZIPに `apex-26.1/`、`apex-26.2/`、`seed.sql` が入っていること |
| GitHub | 組織内の**非公開**リポジトリ。初回プッシュ用に空で用意するか、対象のAPEX版の教材を `main` に登録する。作業ブランチのプッシュとPR作成権限も確認する |

[共通ガイドの設定全体図](apexlang-instructor.md#設定の全体図)

### 3. ADBへの接続とAPEXのアカウントを用意する

1. **OCIコンソール → 対象ADB → Launch APEX** を開きます。操作担当者のPCと回線で、APEXのURLとDB接続先の両方へ到達できることを確認します。接続方式は環境のTLS・mTLS設定に合わせます。
2. APEXの管理者アカウントで **Administration Services → Create Workspace** を開きます。演習用の既存スキーマを使う場合は **Existing Schema** を選択します。新設する場合は組織の手順で演習専用スキーマを用意します。
3. **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** で、対象のワークスペースと演習用スキーマの組み合わせを確認します。

   ![ワークスペースに解析スキーマを割り当てた状態の例。設定時は自分の演習用ワークスペースと解析スキーマの組み合わせを確認する](images/apexlang-setup/admin-workspace-schema.png)

4. App Builderで操作するための演習用開発者アカウントを用意します。アプリ実行用のアカウントは **Workspace Administration → Manage Users and Groups → Create User** で登録します。実行だけを行うアカウントの開発者・管理者権限はオフにします。教材は **Oracle APEX Accounts** でサインインします。

   ![実行用ユーザーの登録例。管理者ユーザーと開発者ユーザーを両方「いいえ」にすると、実行用のEnd Userになる](images/apexlang-setup/admin-runtime-user-ready.png)

図のワークスペース名とユーザー名は例です。SQLclの**DBユーザー**とブラウザーの**APEXユーザー**は用途が異なります。アプリ実行用アカウントが対象ワークスペースで使用できることを確かめます。

[共通ガイド｜ワークスペースと解析スキーマ](apexlang-instructor.md#2-apexワークスペースと解析スキーマを用意する) · [共通ガイド｜実行用ユーザー](apexlang-instructor.md#3-apexの実行用ユーザーを登録する)

### 4. 操作PCから演習用スキーマへ接続する

1. 操作PCから演習用ADBの接続情報を確認します。mTLSの場合はウォレットZIPを作業フォルダの外に置きます。次は入力例です。ウォレットのパス、DBユーザー、TNS名を対象の値に置き換えます。

```text
sql /nolog
```

```sql
set cloudconfig /path/to/wallet.zip
connect TRAINING_SCHEMA@TRAINING_TNS
```

TLS接続の環境では、対象ADBの接続文字列を使います。[共通ガイド｜SQLcl接続の確認](apexlang-instructor.md#5-sqlclで対象adbとビューを確認する)

2. SQLclで聞かれたらDBパスワードを本人が入力します。接続後にDB名、ログインしたユーザー、現在のスキーマ、APEXの版を確認します。

```sql
select sys_context('USERENV', 'DB_NAME') as db_name,
       user as db_user,
       sys_context('USERENV', 'CURRENT_SCHEMA') as current_schema
  from dual;
select version_no from apex_release;
```

`DB_USER` と `CURRENT_SCHEMA` が演習用の解析スキーマに一致すれば次へ進みます。接続できない場合は、接続先・回線・TLS設定・DBユーザーのログイン権限を順に確認します。

### 5. デモデータ4件を用意する

1. 演習キットを展開します。SQLclで `pwd` を実行して現在のフォルダを確認します。`seed.sql` があるフォルダへ `cd` で移動します。
2. 演習用DBと解析スキーマの一致を確認し、下の引数を実際のスキーマ名に置き換えます。`seed.sql` は演習テーブルを作り、デモデータを登録するためのスクリプトです。演習用のスキーマで実行します。

```sql
@seed.sql TRAINING_SCHEMA
```

3. 北支店と西支店が2件ずつ表示されることを確認します。既存の同名表を検出したというエラーが出た場合は、対象を確かめてから別の演習用スキーマを用意します。

### 6. 変更前のアプリを配置して実行する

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

5. **Import successful** とアプリIDを確認し、App Builderで対象のアプリを開きます。**Run Application** から実行用APEXアカウントでログインし、**「申請一覧」と4件**の表示を確認します。この実行URLを控え、手順10でも同じURLを使います。

### 7. 演習用のGitHubリポジトリを用意する

1. 組織で許可されたGitHubの所有先で演習用リポジトリを作成し、可視性を **Private** にします。既に演習用リポジトリがある場合は、可視性を確認して使います。手順8で初回コミットをプッシュする場合は、作成画面でREADME、`.gitignore`、ライセンスの自動追加を選ばず、空にしておきます。
2. 自分のGitHubアカウントで、作業ブランチのプッシュとPR作成が可能かを確認します。空のリポジトリでは `main` の初回プッシュ権限も確認します。組織のルールで `main` を直接初期化できない場合は、組織の手順でベース版を登録してから進みます。
3. 非公開リポジトリのURL、対象APEXリリース、SQLclの接続先、ワークスペース、解析スキーマ、アプリID・別名、実行URLを手元に控えます。ウォレットと資格情報は実習のリポジトリの外に保管します。

[GitHub公式｜ローカルのコードをリポジトリに追加](https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github) · [共通ガイド｜アプリの配置と動作確認](apexlang-instructor.md#6-確認用アプリを検証して配置する)

---

## 申請ポータルを変更する

Claude Codeで見出しを1行変更し、SQLclで検査して同じアプリに反映します。**同じ実行URLに「申請一覧（演習）」とデモデータ4件が表示され、PRの Files changed に見出し1行の変更が出れば完了です。** マージやGitHub Actionsからの配備は勉強会で扱います。

### 8. 変更前の教材をGitHubに登録する

![操作PCで見出しを変更し、実習用の非公開リポジトリに作業ブランチをプッシュ。プルリクエストのFiles changedでmainと比べ、見出し1行の差分を確認する流れ](images/apexlang-portal/private-repo-and-pr.png)

以下は、新規の空の非公開リポジトリを利用するときの手順です。演習用の `main` が準備済みなら、そのリポジトリをクローンします。`main` の `.apex/apexlang.json` を開き、`mmdVersion` が手順6で選んだ教材と一致することを確かめます。`application.apx` と変更前の見出しも確認し、以降はクローンしたフォルダで[手順9](#9-作業ブランチで見出しを変える)に進みます。

1. GitHubで組織名・リポジトリ名・**Private** 表示を確認し、HTTPSのURLをコピーします。
2. `application.apx` のあるフォルダをターミナルで開きます。既に別のリポジトリの配下にいる場合は、演習専用の作業フォルダを開き直します。
3. 以下を1行ずつ実行します。26.2の教材では `supporting-objects` もステージに追加します。

```bash
git init -b main
git add -- .apex application.apx deployments page-groups.apx pages shared-components
```

```bash
# supporting-objects がある教材だけ
git add -- supporting-objects
```

4. `git diff --cached --name-only` で教材ファイルだけが並ぶことを確認し、初回コミットを作ります。Gitが氏名とメールアドレスの設定を求めた場合は、組織で使用する値をこのリポジトリに設定します。

```bash
git commit -m "Add workshop baseline"
```

5. 下のURLをコピーしたURLに置き換えて登録します。`git remote -v` の push 先まで照合してから、`main` をプッシュします。

```bash
git remote add origin https://github.com/GITHUB-OWNER/EXERCISE-REPO.git
git remote -v
git push -u origin main
```

6. GitHubで `main` を開き、ファイル一覧に `application.apx` が表示されることを確認します。

### 9. 作業ブランチで見出しを変える

1. `main` から作業ブランチを切ります。

```bash
git switch main
git switch -c workshop/request-list-title
```

2. 同じ作業フォルダをClaude Codeで開き、次の指示を貼ります。

```text
pages/p00001-home.apx の requests リージョンにある title の値だけを、
「申請一覧」から「申請一覧（演習）」に変更してください。
ページ自体の title、データを取得するSQL、認証設定は編集対象から外してください。
変更後はファイル名と差分を表示し、検査・取り込み・GitHubへの反映の前に止めてください。
```

3. ターミナルで差分を確認します。変更は `requests` リージョンの `title` の1行です。

```bash
git status --short
git diff -- pages/p00001-home.apx
```

### 10. 定義を検査し、同じアプリに反映する

![申請一覧の変更前後の画面例。同じアプリIDと別名で取り込み、同じURLを更新すると見出しが「申請一覧（演習）」に変わり、デモデータ4件は同じ](images/apexlang-portal/same-apex-app-before-after.png)

1. 手順4と同じDBユーザーで接続します。SQLclの `cd` で手順9で編集したフォルダへ移動し、`pwd` でその場所を確認します。
2. 次の値は例です。ワークスペース、解析スキーマ、アプリID、別名を、手順6で開いた**同じ演習アプリ**の値に置き換えます。

```sql
apex validate -input . -workspace TRAINING_WS
```

3. **Validation successful** が出たら、取り込みコマンドを実行します。確認が表示されたらワークスペースとIDを照合して続けます。対象の値が違う場合は、取り込みを止めて手順7で控えた設定値を確認してください。

```sql
apex import -input . -workspace TRAINING_WS -schema TRAINING_SCHEMA -id 9100 -alias training-portal
```

4. **Import successful** とアプリIDを確認します。手順6と同じURLを更新し、**「申請一覧（演習）」と4件**が表示されることを確認します。変更から画面確認までにかかった時間と、AIの編集を手直しした箇所を控えます。

### 11. GitHubに作業ブランチを送り、PRで差分を見る

1. `git remote -v` で演習用の非公開リポジトリを再確認し、変更したファイルだけをステージに追加します。

```bash
git add -- pages/p00001-home.apx
git diff --cached -- pages/p00001-home.apx
git commit -m "Update request list heading"
git push -u origin workshop/request-list-title
```

2. GitHubで **Compare & pull request** を開きます。**base** は `main`、**compare** は `workshop/request-list-title` です。
3. タイトルに「申請一覧の見出しを変更」と記入し、説明欄に変更後の見出しとデモデータ4件を確認した結果を書きます。**Create pull request** を押します。
4. **Files changed** を開き、`pages/p00001-home.apx` の見出し1行が変更されていれば完了です。PRのURLは組織で許可された共有先に控えます。

### 接続や権限で進めない場合

| 状況 | 先に確認すること |
| --- | --- |
| SQLclからADBに接続できない | 定義の編集と `sql /nolog` → `apex validate -input .` まで進めます。実行画面の確認は接続できてから行います。 |
| 定義検査が失敗した | エラーに出たファイル名・行と、選んだ教材の版を確認します。検査が通ってから取り込みます。 |
| GitHubへのプッシュやPR作成ができない | 未コミットの場合は `git diff HEAD -- pages/p00001-home.apx` でローカルの差分を確認します。コミット済みの場合は `git diff main...HEAD -- pages/p00001-home.apx` を使います。 |
| アプリへログインできない | 実行URLとワークスペース、実行用APEXアカウントの状態を手順3と照合します。 |

[GitHub公式｜ローカルのコードをリポジトリに追加](https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github) · [GitHub公式｜プルリクエストを作成](https://docs.github.com/ja/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request)
