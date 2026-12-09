# Oracle APEXlang ハンズオン｜申請ポータル

お客様のご担当者1名が、同じPCで当日の準備からPRの確認まで進めます。

![実習は3段階。手順1〜4でPC・APEXを設定してSQLclで接続、手順5〜8で変更前のアプリとGitHubのmainを準備、手順9〜11で見出しを変更して同じアプリへの反映とPRの1行差分を確認](images/apexlang-portal/workshop-roadmap.png)

**ゴール**　同じ実行URLに「申請一覧（演習）」とデモデータ4件が表示され、プルリクエスト（PR）で見出し1行の差分を確認できること。

最初にこの手順書、OCIコンソール、GitHubをブラウザーの別タブに開きます。端末では **「ターミナル」** がOSのコマンドを入力する画面、**「SQLcl」** が `SQL>` と表示される画面です。Gitの操作用に、SQLclとは別のターミナルを使います。

既に設定済みの手順は、末尾の **「次へ進む目安」** を確認してから次に進みます。

## 実習環境を準備する

**現在地 1/3｜準備（手順1〜4）**

SQLclで演習用の解析スキーマとAPEXリリースを確認できたら、手順5へ進みます。SQLclとAPEXには、それぞれの画面に対応したアカウントを使います。

### 準備 1/11｜操作するPCを準備する

| 開くもの | 確認すること |
| --- | --- |
| エクスプローラー／Finder | 配布されたZIPを展開し、`apex-26.1/`、`apex-26.2/`、`seed.sql` が並ぶフォルダを開きます。 |
| ターミナル（PowerShellなど） | `java -version`、`sql -version`、`git --version` を1行ずつ実行します。教材にはJava 17または21、SQLcl 26.3.0以上を使います。 |
| Claude Code | 起動できることと、Oracleの `apex`・`db` スキルを参照できることを確認します。実際に編集するフォルダは手順9で開きます。 |
| GitHub | ブラウザーで演習に使う組織のアカウントにサインインします。リポジトリの準備とターミナルからのプッシュは手順7・8で行います。 |

接続情報とウォレットはGitの作業フォルダの外に置きます。パスワードを入力する間は、Zoomの画面共有を一時停止します。

**次へ進む目安**　ZIPの中身を表示でき、Java・SQLcl・Gitのバージョンが表示され、Claude CodeとGitHubを開ける。

### 準備 2/11｜対象環境と設定値を確認する

**ブラウザー｜OCIコンソール → Oracle AI Database → Autonomous AI Database（ADB）**

1. リージョンとコンパートメントを選び、演習用ADBの名前と状態を確認します。作業先が組織で承認された演習用ADBで、利用可能な状態であることを確かめます。
2. 詳細画面の **Database connection（データベース接続）** を開きます。SQLclで使う方式を確認し、mTLSならウォレットZIPとTNS名、TLSなら接続文字列を手元に用意します。
3. 演習用ワークスペース・解析スキーマ・アプリID・別名を控えます。例は `TRAINING_WS`、`TRAINING_SCHEMA`、`9100`、`training-portal` です。既に演習用アプリがある場合は、そのIDと別名を使います。初回配置の空き確認は手順6で行います。

**次へ進む目安**　対象ADBの詳細画面が開き、接続方式と演習用ワークスペース・解析スキーマの組み合わせを確認できる。対象ADBを特定できない場合は、準備した環境を確認してから進む。

### 準備 3/11｜ADBへの接続とAPEXのアカウントを用意する

**ブラウザー｜対象ADBのAPEXインスタンスから「Launch APEX（APEXの起動）」**

1. APEXのサインイン画面で **Administration Services（管理サービス）** を開きます。ADBの管理者認証を使う画面では、対象ADBの `ADMIN` パスワードで管理サービスに入ります。
2. 演習用ワークスペースがなければ **Create Workspace（ワークスペースの作成）** を開きます。既存の演習用DBユーザーを使う場合は **Existing Schema** を選び、**Database User** と **Workspace Name** に手順2の値を入力します。新しい解析スキーマも必要なら **New Schema** で演習用DBユーザーを用意します。フォームにワークスペース・ユーザー名とパスワードがあれば、App Builderにサインインする管理者の値を設定します。
3. **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** を開き、対象の **Workspace** と **Schema** が同じ行にあることを確認します。既に用意されているワークスペースも同じように確認します。

   ![ワークスペースに解析スキーマを割り当てた状態の例。設定時は自分の演習用ワークスペースと解析スキーマの組み合わせを確認する](images/apexlang-setup/admin-workspace-schema.png)

4. 別タブで通常のAPEXサインイン画面を開き、演習ワークスペースに入れる管理者または開発者の資格情報でサインインします。**Workspace** の入力欄があれば演習用の名前を指定し、**App Builder** が表示されることを確認します。
5. 実行用ユーザーがなければ、ワークスペース管理者で **Administration → Manage Users and Groups → Create User** を開きます。演習ワークスペースに実行用ユーザーを登録し、管理者・開発者は両方オフ、アカウントは **Unlocked（ロック解除済み）** にします。実際のアプリへのサインインは手順6で確認します。

   ![実行用ユーザーの登録例。管理者ユーザーと開発者ユーザーを両方「いいえ」にすると、実行用のEnd Userになる](images/apexlang-setup/admin-runtime-user-ready.png)

**次へ進む目安**　管理サービスで正しいスキーマの割り当てが見え、通常のAPEX画面で **App Builder** が開く。演習用ワークスペースに実行用ユーザーが登録されている。

### 準備 4/11｜操作PCから演習用スキーマへ接続する

**ターミナル → SQLcl｜DBユーザーで接続**

1. ターミナルで `sql /nolog` を実行し、`SQL>` が出たら、手順2で用意した方式のコマンドを入力します。
   - **mTLS**　ウォレットZIPのパス、演習用DBユーザー、TNS名を実際の値に置き換えます。

     ```sql
     set cloudconfig /path/to/wallet.zip
     connect TRAINING_SCHEMA@TRAINING_TNS
     ```

   - **TLS**　演習用DBユーザーと、**Database connection** でコピーしたTLS接続文字列を使います。次の `(description=...)` は、コピーした文字列全体に置き換えます。

     ```sql
     connect TRAINING_SCHEMA@"(description=...)"
     ```

2. SQLclにパスワード入力が出たら、演習用DBユーザーのパスワードを入力します。接続後に次を実行します。

```sql
select sys_context('USERENV', 'DB_UNIQUE_NAME') as db_unique_name,
       user as db_user,
       sys_context('USERENV', 'CURRENT_SCHEMA') as current_schema
  from dual;
select version_no from apex_release;
```

接続先に確信が持てない場合は、対象ADBの **Database Actions → SQL** で最初の問い合わせを実行し、SQLclと同じ `DB_UNIQUE_NAME` が返るかを確認します。

**次へ進む目安**　演習用ADBに接続し、`DB_USER` と `CURRENT_SCHEMA` が手順3で割り当てたスキーマと一致する。`VERSION_NO` が表示され、手順6で使う教材の版を選べる。

## 変更前の状態をそろえる

**現在地 2/3｜変更前（手順5〜8）**

APEXに「申請一覧」とデモデータ4件が表示され、非公開リポジトリの `main` に変更前の教材があれば、手順9へ進みます。

### 変更前 5/11｜デモデータ4件を用意する

**SQLcl｜手順4の接続を使う**

1. `pwd` で作業場所を確認し、`cd` で手順1で開いた `seed.sql` のあるフォルダへ移動します。
2. 接続中のDBユーザーと解析スキーマが手順4で確認した値かを確かめ、下の引数を実際のスキーマ名に置き換えて実行します。

```sql
@seed.sql TRAINING_SCHEMA
```

実行中に対象スキーマや同名表のエラーが出た場合は、対象を確認してから再開します。リポジトリにはアプリの定義だけを置き、データの投入はこの演習用スキーマで行います。

**次へ進む目安**　SQLclの結果に `BRANCH_NAME` と `REQUEST_COUNT` が出て、北支店・西支店が各2件と表示される。

### 変更前 6/11｜変更前のアプリを配置して実行する

**ブラウザーで配置先を確認 → SQLclで取り込む → ブラウザーで実行**

1. **初めて配置する場合**は、管理サービスの **Manage Workspaces → Manage Applications → Application Attributes** を開き、使用するアプリIDがインスタンス全体で未使用、別名が演習ワークスペースで未使用であることを確認します。準備済みの演習用アプリを使う場合は、App Builderのアプリ一覧でワークスペース・ID・別名を照合し、手順5のデモデータを使う変更前のアプリなら、最後の実行確認へ進みます。
2. SQLclで、手順4の `VERSION_NO` に対応する `apex-26.1/` または `apex-26.2/` に `cd` で移動します。ファイル一覧で `application.apx` が入っているフォルダです。
3. 実際のワークスペース名に置き換えて、定義検査を実行します。

```sql
apex validate -input . -workspace TRAINING_WS
```

4. **Validation successful.** を確認します。教材では `faviconHtml` の非推奨警告が出ることがあります。定義エラーがなく、検査が成功してから、ワークスペース・スキーマ・ID・別名を実際の値に置き換えて取り込みます。確認が出た場合は、演習用の対象か照合します。

```sql
apex import -input . -workspace TRAINING_WS -schema TRAINING_SCHEMA -id 9100 -alias training-portal
```

5. **Import successful.** と対象IDを確認したら、App Builderのタブを更新します。演習ワークスペースで同じIDのアプリを開き、**Run Application（アプリケーションの実行）** を押します。アプリのログイン画面で、手順3の **実行用APEXユーザー** を入力します。別のユーザーで一覧が開いた場合は、実行画面のユーザー名メニューで **Sign Out** を選び、実行用ユーザーで入り直します。初回にパスワード変更を求められた場合は、変更後に入り直します。

**次へ進む目安**　実行画面に **「申請一覧」** とデモデータ4件が表示される。そのアプリの実行URLを控え、手順10でも同じURLを使う。

### 変更前 7/11｜演習用のGitHubリポジトリを用意する

**ブラウザー｜GitHubの右上の「＋」→ New repository**

1. **演習用リポジトリが未作成の場合**は、**Owner** に演習用の組織、**Repository name** に演習用の名前を選び、**Private** にします。空から用意する場合は、README、`.gitignore`、ライセンスの自動追加を選ばず、**Create repository** を押します。
2. 作成済みの演習用リポジトリを使う場合は、そのページを開いて **組織名・リポジトリ名・Private表示** を確認します。ファイル欄で、空のリポジトリか、演習用の `main` があるかを見分けます。
3. 空の場合は **Quick setup**、登録済みの場合は **Code → HTTPS** でURLをコピーします。空の場合に `main` へプッシュできるか、作業ブランチをプッシュしてPRを作れるかを確認します。組織のルールで `main` を初期化できない場合は、組織の手順でベース版を入れてから進みます。

**次へ進む目安**　対象の非公開リポジトリを開け、HTTPSのURLが分かる。空なら手順8の **A**、教材が登録済みなら **B** に進む。

### 変更前 8/11｜変更前の教材をGitHubに登録する

**ターミナル｜Gitを実行する画面**

**A｜GitHubにQuick setupが表示され、まだファイルがない**

1. 手順6で選んだ `application.apx` のあるフォルダをターミナルで開きます。`pwd` と `git rev-parse --show-toplevel` で作業場所を確認します。別プロジェクトのGitリポジトリが表示された場合は、演習専用のフォルダに移動します。
2. 下を1行ずつ実行します。26.2の教材で `supporting-objects` がある場合は、そのフォルダも追加します。

```bash
git init -b main
git add -- .apex application.apx deployments page-groups.apx pages shared-components
```

```bash
# supporting-objects がある教材だけ
git add -- supporting-objects
```

3. `git diff --cached --name-only` に教材ファイルだけが並ぶことを確認し、コミットします。Gitが氏名やメールアドレスの設定を求めた場合は、組織で使用する値をこのリポジトリに設定します。

```bash
git commit -m "Add workshop baseline"
```

4. 手順7のURLに置き換えて、`origin` を登録します。結果の **push** 行が、確認した非公開リポジトリのURLと一致することを見ます。

```bash
git remote add origin https://github.com/GITHUB-OWNER/EXERCISE-REPO.git
git remote -v
```

5. 一致を確認できたら、`main` をプッシュします。認証を求められたら、組織のアカウントでサインインします。

```bash
git push -u origin main
```

**B｜GitHubの `main` に変更前の教材がある**

1. ブラウザーで対象リポジトリの `main` を表示し、`application.apx` があることを確認します。
2. ターミナルで演習キットとは別の作業場所を開き、手順7のURLに置き換えてクローンします。

```bash
git clone --branch main https://github.com/GITHUB-OWNER/EXERCISE-REPO.git
```

3. 作られたフォルダを開き、`.apex/apexlang.json` の `mmdVersion` が手順6で使った教材と一致すること、`pages/p00001-home.apx` の `requests` リージョンの見出しが「申請一覧」であることを確認します。以降はこのクローンしたフォルダを使います。

**次へ進む目安**　どちらの分岐でも、GitHubの `main` に `application.apx` が表示され、操作PCの作業フォルダで `git status --short` を実行すると変更が表示されない。

## 申請ポータルを変更する

**現在地 3/3｜実習（手順9〜11）**

Claude Codeで見出しを1行変え、SQLclで同じアプリに反映します。ブラウザーとPRで確認したら実習は完了です。マージやGitHub Actionsからの配備は勉強会で扱います。

### 実習 9/11｜作業ブランチで見出しを変える

**Git用のターミナル → Claude Code → ターミナル**

1. 手順8で確認した作業フォルダをターミナルで開き、`main` からブランチを切ります。

```bash
git switch main
git switch -c workshop/request-list-title
git branch --show-current
```

2. `workshop/request-list-title` が返ったら、そのフォルダでClaude Codeを起動します（ターミナルから開く場合は `claude`）。次の指示を貼ります。

```text
pages/p00001-home.apx の requests リージョンにある title の値だけを、
「申請一覧」から「申請一覧（演習）」に変更してください。
ページ自体の title、データを取得するSQL、認証設定は編集対象から外してください。
変更後はファイル名と差分を表示し、検査・取り込み・GitHubへの反映の前に止めてください。
```

3. Git用のターミナルに戻り、差分を確認します。

```bash
git status --short
git diff -- pages/p00001-home.apx
```

**次へ進む目安**　変更ファイルは `pages/p00001-home.apx` だけ。差分は `requests` リージョンの `title` が「申請一覧」から「申請一覧（演習）」に変わった1行。

### 実習 10/11｜定義を検査し、同じアプリに反映する

![申請一覧の変更前後の画面例。同じアプリIDと別名で取り込み、同じURLを更新すると見出しが「申請一覧（演習）」に変わり、デモデータ4件は同じ](images/apexlang-portal/same-apex-app-before-after.png)

**SQLcl → ブラウザー｜手順6と同じアプリに反映**

1. SQLclに戻ります。切断していた場合は手順4の演習用DBユーザーで接続します。SQLclの `cd` で手順9で実際に編集したフォルダへ移動し、`pwd` でその場所を確認します。手順8でクローンした場合は、クローン先のフォルダを指定します。
2. 実際のワークスペース名に置き換え、定義検査を実行します。

```sql
apex validate -input . -workspace TRAINING_WS
```

3. **Validation successful.** を確認します。手順6で表示したワークスペース・解析スキーマ・アプリID・別名と同じ値に置き換え、取り込みます。確認の表示が出たら手順7で控えた値と照合します。違う対象が出た場合は取り込みを止めます。

```sql
apex import -input . -workspace TRAINING_WS -schema TRAINING_SCHEMA -id 9100 -alias training-portal
```

4. **Import successful.** とアプリIDを確認し、手順6のアプリ実行タブで同じURLを再読み込みします。変更から画面確認までの時間と、手で修正した箇所を控えます。

**次へ進む目安**　同じURLで見出しが **「申請一覧（演習）」** に変わり、デモデータ4件が表示される。

### 実習 11/11｜GitHubに作業ブランチを送り、PRで差分を見る

![操作PCで見出しを変更し、実習用の非公開リポジトリに作業ブランチをプッシュ。プルリクエストのFiles changedでmainと比べ、見出し1行の差分を確認する流れ](images/apexlang-portal/private-repo-and-pr.png)

**Git用のターミナル → ブラウザー｜非公開リポジトリでPRを作る**

1. 手順9の作業フォルダで `git branch --show-current` と `git remote -v` を実行し、作業ブランチと非公開リポジトリの **push** 先を再確認します。
2. 変更したファイルを追加し、ステージした差分が見出し1行だけかを確認します。

```bash
git add -- pages/p00001-home.apx
git diff --cached --name-only
git diff --cached -- pages/p00001-home.apx
```

3. 確認できたら、コミットして作業ブランチをプッシュします。

```bash
git commit -m "Update request list heading"
git push -u origin workshop/request-list-title
```

4. ブラウザーで非公開リポジトリを再読み込みします。**Compare & pull request** を開きます。ボタンが出なければ **Pull requests → New pull request** から比較画面を開きます。**base** が `main`、**compare** が `workshop/request-list-title` で、両方とも演習用のリポジトリであることを確認します。
5. タイトルを「申請一覧の見出しを変更」とし、説明欄に新しい見出しとデモデータ4件を確認した結果を書いて **Create pull request** を押します。
6. 作成したPRの **Files changed** を開き、`pages/p00001-home.apx` の見出し1行を確認します。PRのURLは組織で許可された共有先に控えます。

**実習完了**　APEXの実行画面に新しい見出しと4件が表示され、PRに同じ1行の変更が出ている。ここで操作を終えます。

## 接続や権限で進めない場合

| 状況 | 先に確認すること |
| --- | --- |
| SQLclからADBに接続できない | 対象のAPEX版と教材が確認できていれば、作業フォルダで手順9の編集と `sql /nolog` → `apex validate -input .` まで進められます。データ投入と取り込みは接続を確認してから行います。 |
| 定義検査が失敗した | エラーに出たファイル名・行と、選んだ教材の版を確認します。検査が通ってから取り込みます。 |
| GitHubへのプッシュやPR作成ができない | 未コミットの場合は `git diff HEAD -- pages/p00001-home.apx` でローカルの差分を確認します。コミット済みの場合は `git diff main...HEAD -- pages/p00001-home.apx` を使います。 |
| アプリへログインできない | 実行URLとワークスペース、実行用APEXアカウントの状態を手順3と照合します。 |

<details>
<summary>補足資料｜セットアップや操作に迷ったとき</summary>

<ul>
<li><a href="apexlang.md#事前準備pcに用意するもの">Java・SQLcl・Oracleスキルの準備</a></li>
<li><a href="apexlang-instructor.md#設定の全体図">APEXワークスペース・実行用ユーザー・SQLclの設定例</a></li>
<li><a href="https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github">GitHub公式｜ローカルのコードをリポジトリに追加</a></li>
<li><a href="https://docs.github.com/ja/pull-requests/how-tos/create-pull-requests/creating-a-pull-request">GitHub公式｜プルリクエストを作成</a></li>
</ul>

</details>
