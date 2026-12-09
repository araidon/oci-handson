# Oracle APEXlang ハンズオン｜申請ポータルの変更

申請ポータルの見出しをClaude Codeで1行変更し、SQLclで検査して同じアプリに反映します。操作担当者1名が画面を共有し、参加者全員で画面とプルリクエスト（PR）の差分を確認します。

**実習の完了条件**は、同じアプリの実行URLに **「申請一覧（演習）」とデモデータ4件**が表示され、PRの **Files changed** に見出し1行の変更が出ることです。PRの作成まで行い、マージやGitHub Actionsからの配備は勉強会で扱います。

[設定担当者ガイド](apexlang-portal-instructor.md)

## 1. 操作するPCを準備する

| 用意するもの | 確認すること |
| --- | --- |
| 演習キット（ZIP） | 設定担当者から受け取り、個人の作業フォルダに展開します。 |
| JavaとSQLcl | ターミナルで `java -version` と `sql -version` を実行します。今回の教材は Java 17または21、SQLcl 26.3.0以上を使います。 |
| Claude CodeとGit | 手元でClaude Codeを開き、Oracleの `apex`・`db` スキルと `git --version` を確認します。 |
| SQLclの接続情報 | 演習用ADBの接続先、DBユーザー、接続方式を設定担当者から受け取ります。mTLSの場合はウォレットZIPも使います。 |
| APEXの実行情報 | 演習用ワークスペース、解析スキーマ、アプリID、別名、実行用APEXアカウントを確認します。 |
| 演習用GitHubリポジトリ | 組織内の非公開リポジトリをブラウザーで開き、操作PCでプッシュとPR作成ができることを確認します。 |

接続情報とウォレットはリポジトリの外に置きます。パスワードはSQLclまたはブラウザーの入力欄に本人が入力します。Zoomで共有する場合は、資格情報が見えない状態にしてから操作を再開してください。

[Java・SQLcl・Oracleスキルの準備方法](apexlang.md#事前準備pcに用意するもの)

## 2. ADBに接続し、変更前の画面を開く

1. App Builderのリリースを確認します。APEX 26.1なら `apex-26.1`、26.2なら `apex-26.2` を開きます。実習中は同じ版のフォルダを使います。
2. `application.apx` のあるフォルダでターミナルを開き、`sql /nolog` を実行します。設定担当者から指定された接続でログインします。
3. SQLclで次の問い合わせを実行します。ユーザーとスキーマが案内された解析スキーマに一致し、APEXの版が選んだ教材と一致することを確認します。

```sql
select user as db_user, sys_context('USERENV', 'CURRENT_SCHEMA') as current_schema
  from dual;
select version_no from apex_release;
```

4. 初回配置が済んでいれば、案内されたアプリの実行URLを開きます。未配置の場合は、設定担当者と[初回配置の手順](apexlang-portal-instructor.md#5-変更前のアプリを配置して実行する)を進めます。
5. 実行用APEXアカウントでログインします。見出しが **「申請一覧」** で、北支店・西支店のデモデータが2件ずつ表示されれば準備完了です。このURLを開いたままにします。

## 3. 変更前の教材をGitHubに登録する

![操作PCで見出しを変更し、実習用の非公開リポジトリに作業ブランチをプッシュ。プルリクエストのFiles changedでmainと比べ、見出し1行の差分を確認する流れ](images/apexlang-portal/private-repo-and-pr.png)

以下は、新規の空の非公開リポジトリを利用するときの手順です。演習用の `main` が準備済みなら、そのリポジトリをクローンします。`main` の `.apex/apexlang.json` を開き、`mmdVersion` が手順2で選んだ教材と一致することを確かめます。`application.apx` と変更前の見出しも確認し、以降はクローンしたフォルダを使います。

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

## 4. 作業ブランチで見出しを変える

1. `main` から作業ブランチを切ります。

```bash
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

## 5. 定義を検査し、同じアプリに反映する

![申請一覧の変更前後の画面例。同じアプリIDと別名で取り込み、同じURLを更新すると見出しが「申請一覧（演習）」に変わり、デモデータ4件は同じ](images/apexlang-portal/same-apex-app-before-after.png)

1. 手順2と同じDBユーザーで接続します。SQLclで `pwd` を実行し、`application.apx` がある作業フォルダを確認します。
2. 次の値は例です。ワークスペース、解析スキーマ、アプリID、別名を、手順2で表示した**同じ演習アプリ**の値に置き換えます。

```sql
apex validate -input . -workspace TRAINING_WS
```

3. **Validation successful** が出たら、取り込みコマンドを実行します。確認が表示されたらワークスペースとIDを照合して続けます。対象の値が違う場合は、取り込みを止めて設定担当者に確認してください。

```sql
apex import -input . -workspace TRAINING_WS -schema TRAINING_SCHEMA -id 9100 -alias training-portal
```

4. **Import successful** とアプリIDを確認します。手順2と同じURLを更新し、**「申請一覧（演習）」と4件**が表示されることを確認します。変更から画面確認までにかかった時間と、AIの編集を手直しした箇所を控えます。

## 6. GitHubに作業ブランチを送り、PRで差分を見る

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

## 接続や権限で進めない場合

| 状況 | 先に確認すること |
| --- | --- |
| SQLclからADBに接続できない | 定義の編集と `sql /nolog` → `apex validate -input .` まで進めます。実行画面の確認は接続できてから行います。 |
| 定義検査が失敗した | エラーに出たファイル名・行と、選んだ教材の版を確認します。検査が通ってから取り込みます。 |
| GitHubへのプッシュやPR作成ができない | 未コミットの場合は `git diff HEAD -- pages/p00001-home.apx` でローカルの差分を確認します。コミット済みの場合は `git diff main...HEAD -- pages/p00001-home.apx` を使います。 |
| アプリへログインできない | 実行URLとワークスペース、実行用APEXアカウントの状態を設定担当者と確認します。 |

[GitHub公式｜ローカルのコードをリポジトリに追加](https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github) · [GitHub公式｜プルリクエストを作成](https://docs.github.com/ja/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request)
