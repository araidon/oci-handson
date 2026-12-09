# Oracle APEXlang ハンズオン｜申請ポータル

お客様のご担当者1名が、自分のPCの **Claude Code** に指示を貼り、端末のコマンドも依頼します。ブラウザーでのAPEX設定・GitHubのサインイン・PR作成は、ご自身で進めます。

![実習は3段階。手順1〜4でPC・APEXを設定してSQLclで接続、手順5〜8で変更前のアプリとGitHubのmainを準備、手順9〜11で見出しを変更して同じアプリへの反映とPRの1行差分を確認](images/apexlang-portal/workshop-roadmap.png)

**ゴール**　同じ実行URLに「申請一覧（演習）」とデモデータ4件が表示され、プルリクエスト（PR）で見出し1行の差分を確認できること。

最初に手順書、OCIコンソール、GitHubをブラウザーで開きます。Claude Codeは **操作PC上のローカルセッション** で使い、同じ会話に上から順に指示を貼ります。認証が必要な画面ではご自身で入力し、パスワードやトークンはチャットに貼りません。データ投入・取り込み・プッシュの前に、Claude Codeが表示した対象とコマンドを確認して実行を指示します。コマンドの許可画面が出たら、対象と操作を確認して許可します。

既に設定済みの手順は、末尾の **「次へ進む目安」** を確認してから次に進みます。

## 実習環境を準備する

**現在地 1/3｜準備（手順1〜4）**

Claude Codeから、演習用のSQLcl接続を使って解析スキーマとAPEXリリースを確認できたら、手順5へ進みます。

### 準備 1/11｜操作するPCを準備する

**自分で開く画面**　エクスプローラー／Finderで演習キットのZIPを展開します。Claude Codeで、`seed.sql` と `apex-26.1/`、`apex-26.2/` が並ぶフォルダを開きます。

**Claude Codeに貼る**

```text
今開いている作業フォルダを表示して。seed.sql と apex-26.1/、apex-26.2/ があるか確認し、
java -version、sql -version、git --version の結果をまとめて。
Oracleの apex と db のスキルを参照できるかも確認して。

以降はこの演習フォルダと、私が指定する演習用ADB・非公開GitHubリポジトリだけを使って。
接続先が違う、認証入力が必要、またはコマンドが失敗した場合は止めて状況を教えて。
パスワードやトークンはチャットで求めないで。DBへの書き込みとプッシュは、
対象とコマンドを表示し、私がその操作を指示してから行って。
この手順は確認だけ。ファイルの編集やDB・GitHubへの変更はまだ行わないで。
```

**次へ進む目安**　Claude Codeが演習フォルダと教材の中身、Git・Java・SQLclのバージョンを表示する。Javaは17または21、SQLclは26.3.0以上を使います。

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

**Claude Codeに貼る**　`〈 〉` に演習用の設定値を入れます。操作PCの同じOSユーザーで登録し、パスワード入力を求められず再接続できるSQLclの接続名を使います。

```text
私の操作PCに登録済みの SQLcl 接続名「〈演習用接続名〉」を使って。
新しいSQLclでその接続名だけを指定し、DB_UNIQUE_NAME、USER、CURRENT_SCHEMA と
apex_release の VERSION_NO を読み取りで表示して。実行結果を見せたところで止めて。
対象ADBの DB_UNIQUE_NAME は「〈分かる場合は記入〉」、USERとCURRENT_SCHEMAは
「〈演習用の解析スキーマ〉」を想定しています。
値が違う場合や、認証入力を求められた場合は止めて。
```

**次へ進む目安**　Claude Codeの結果で演習用ADB、DBユーザー、解析スキーマが一致し、`VERSION_NO` を確認できる。接続先が判別できない場合は、対象ADBの **Database Actions → SQL** に表示される `DB_UNIQUE_NAME` と照合します。

<details>
<summary>保存済みの接続がない場合</summary>

組織でパスワード保存が許可されている場合は、操作PCのご自身に見えるターミナルで `sql /nolog` を開き、演習用の接続を一度登録します。認証入力はその端末で行います。次は、演習用の値に置き換える入力例です。

```sql
-- mTLS：ウォレットZIP、DBユーザー、TNS名を指定
connect -save portal -savepwd -cloudconfig /path/wallet.zip TRAINING_SCHEMA@TRAINING_TNS
```

```sql
-- TLS：Database connection でコピーした接続文字列全体を使う
connect -save portal -savepwd TRAINING_SCHEMA@"(description=...)"
```

既に同名の接続があれば別の名前を使います。登録後、上の指示でClaude Codeから再接続できることを確認します。パスワードを保存できない環境では、Claude Codeに各工程のSQLclコマンドを表示させ、自分が接続したSQLclセッションで入力します。Claude Codeはローカルのファイル編集とGit操作に使えます。

</details>

## 変更前の状態をそろえる

**現在地 2/3｜変更前（手順5〜8）**

APEXに「申請一覧」とデモデータ4件が表示され、非公開リポジトリの `main` に変更前の教材があれば、手順9へ進みます。

### 変更前 5/11｜デモデータ4件を用意する

**Claude Codeに貼る**

```text
手順4で確認した演習用の接続名で、DBと接続ユーザー・解析スキーマを再確認して。
実行する seed.sql のパスと、その引数に渡す演習用スキーマ名を表示して。
私が「デモデータを入れて」と返したら、その演習用スキーマで seed.sql を実行して。
対象の不一致や、同名表・権限のエラーが出たら止めて。結果の支店別件数を表示して。
```

**次へ進む目安**　`BRANCH_NAME` と `REQUEST_COUNT` が出て、北支店・西支店が各2件と表示される。

### 変更前 6/11｜変更前のアプリを配置して実行する

**自分で開く画面**　初回配置では、管理サービスの **Manage Workspaces → Manage Applications → Application Attributes** で、アプリIDがインスタンス全体で未使用、別名が演習ワークスペースで未使用であることを確認します。既に変更前の演習用アプリがあれば、ワークスペース・解析スキーマ・ID・別名を照合してClaude Codeに伝え、下の **ブラウザーでの確認** へ進みます。

**Claude Codeに貼る**

```text
手順4の演習用接続を使い、APEXリリースに合う教材フォルダ
（apex-26.1 または apex-26.2）を選んで apex validate を実行して。
使用するフォルダと次の配置先、検査結果を見せて、取り込み前に止めて。

ワークスペース：〈確認済みのワークスペース〉
解析スキーマ：〈確認済みの解析スキーマ〉
アプリID：〈空き確認済みのID〉
別名：〈空き確認済みの別名〉

Validation successful. が出て、私が「このアプリIDに取り込んで」と返したら、
apex import の -input、-workspace、-schema、-id、-alias を明示し、
同じ設定で取り込んで。表示されたワークスペース・アプリIDと結果を教えて。
```

**ブラウザーでの確認**　**Import successful.** と対象IDを見たら、App Builderの演習ワークスペースを更新します。同じIDのアプリを開いて **Run Application（アプリケーションの実行）** を押し、手順3の実行用APEXユーザーでサインインします。別のユーザーで開いた場合は、アプリのユーザー名メニューの **Sign Out** から入り直します。

**次へ進む目安**　**「申請一覧」** とデモデータ4件が表示される。実行タブを開いたままにするか、実行URLを控える。

### 変更前 7/11｜演習用のGitHubリポジトリを用意する

**ブラウザー｜GitHubの右上の「＋」→ New repository**

1. **演習用リポジトリが未作成の場合**は、**Owner** に演習用の組織、**Repository name** に演習用の名前を選び、**Private** にします。空から用意する場合は、README、`.gitignore`、ライセンスの自動追加を選ばず、**Create repository** を押します。
2. 作成済みの演習用リポジトリを使う場合は、そのページを開いて **組織名・リポジトリ名・Private表示** を確認します。ファイル欄で、空のリポジトリか、演習用の `main` があるかを見分けます。
3. 空の場合は **Quick setup**、登録済みの場合は **Code → HTTPS** でURLをコピーします。空の場合に `main` へプッシュできるか、作業ブランチをプッシュしてPRを作れるかを確認します。組織のルールで `main` を初期化できない場合は、組織の手順でベース版を入れてから進みます。

**次へ進む目安**　対象の非公開リポジトリを開け、HTTPSのURLが分かる。空か教材が登録済みかを見分け、手順8の指示に進む。

### 変更前 8/11｜変更前の教材をGitHubに登録する

**Claude Codeに貼る**　手順7でコピーした実習用の非公開リポジトリのHTTPS URLを指定します。

```text
この演習用の非公開リポジトリだけを使ってください。
URL：〈手順7で確認したHTTPS URL〉

空なら、手順6で選んだ application.apx のある教材フォルダだけを使い、Gitの main を用意して。
別のGitリポジトリの一部なら止めて。コミットには .apex、application.apx、deployments、
page-groups.apx、pages、shared-components、存在すれば supporting-objects だけを追加して。
コミットの内容、main、origin の push 先を表示して。
私が「main に登録して」と返すまでプッシュしないで。
確認後に main をプッシュして。

教材が登録済みなら、main を演習フォルダ内の別フォルダにクローンして。
.apex/apexlang.json の mmdVersion を手順6で選んだ教材と比べ、requests リージョンの
見出しが「申請一覧」であることを確認して。違っていたら止めて。
この場合、初回コミットとプッシュは行わないで。

どちらの場合も、次に使う作業フォルダのパスと git status --short の結果を教えて。
```

Gitの認証画面が出たら、演習に使う組織のアカウントでご自身がサインインします。認証エラーが続く場合は、Claude Codeのエラー表示で操作を止めます。

**次へ進む目安**　ブラウザーのGitHubで `main` に `application.apx` が表示され、Claude Codeが示した作業フォルダに未コミットの変更がない。

## 申請ポータルを変更する

**現在地 3/3｜実習（手順9〜11）**

Claude Codeで見出しを1行変え、SQLclで同じアプリに反映します。ブラウザーとPRで確認したら実習は完了です。マージやGitHub Actionsからの配備は勉強会で扱います。

### 実習 9/11｜作業ブランチで見出しを変える

**Claude Codeに貼る**

```text
手順8で確認した作業フォルダを使って。main から workshop/request-list-title を作成して。
pages/p00001-home.apx の requests リージョンの title を
「申請一覧」から「申請一覧（演習）」に変更して。変更はこの1行だけ。
git status --short と git diff で、ファイル名と差分を表示して。
取り込み、コミット、プッシュの前に止めて。
```

**次へ進む目安**　`workshop/request-list-title` で、`pages/p00001-home.apx` のリージョンの `title` が1行だけ変わっている。差分の確認はご自身で行う。

### 実習 10/11｜定義を検査し、同じアプリに反映する

![申請一覧の変更前後の画面例。同じアプリIDと別名で取り込み、同じURLを更新すると見出しが「申請一覧（演習）」に変わり、デモデータ4件は同じ](images/apexlang-portal/same-apex-app-before-after.png)

**Claude Codeに貼る**

```text
手順9で実際に編集したフォルダをSQLclの入力に使って。
手順4の接続でDBと解析スキーマを再確認して。手順6の配置先が分からなければ私に聞いてから、
同じワークスペースに対して apex validate を実行して。
フォルダ、ワークスペース、解析スキーマ、アプリID、別名、検査結果を見せて止めて。

Validation successful. が出て、私が「同じアプリIDに取り込んで」と返したら、
apex import の -input、-workspace、-schema、-id、-alias を明示し、
手順6と同じワークスペース・解析スキーマ・アプリID・別名で取り込んで。
対象やファイルが違ったら止めて。取り込んだアプリIDと結果を表示して。
```

**次へ進む目安**　**Import successful.** と同じIDが返り、手順6と同じ実行URLを再読み込みすると **「申請一覧（演習）」** と4件が表示される。変更からの所要時間と手直しした箇所を控える。

### 実習 11/11｜GitHubに作業ブランチを送り、PRで差分を見る

![操作PCで見出しを変更し、実習用の非公開リポジトリに作業ブランチをプッシュ。プルリクエストのFiles changedでmainと比べ、見出し1行の差分を確認する流れ](images/apexlang-portal/private-repo-and-pr.png)

**Claude Codeに貼る**

```text
手順9の作業フォルダで workshop/request-list-title にいることと、
origin の push 先が手順7の演習用非公開リポジトリであることを照合して。
pages/p00001-home.apx だけをステージし、ファイル名と1行の差分を表示して。
他のファイルが含まれていたら止めて。
私が「このブランチをプッシュして」と返したら、
コミットして作業ブランチを origin にプッシュして。
プッシュ先URLとブランチ名を表示したところで止めて。PRの作成は私が行います。
```

**自分で開く画面**　ブラウザーで演習用リポジトリを再読み込みし、**Compare & pull request** を開きます。出なければ **Pull requests → New pull request** を開きます。**base** を `main`、**compare** を `workshop/request-list-title` にして、見出しと4件を確認した結果を書き、**Create pull request** を押します。

**実習完了**　PRの **Files changed** に、`pages/p00001-home.apx` の見出し1行の差分が表示される。同じ実行URLで新しい見出しと4件を確認できた状態で終えます。

## 接続や権限で進めない場合

| 状況 | 先に確認すること |
| --- | --- |
| SQLclからADBに接続できない | SQLclとClaude Codeが同じPC・OSユーザーで動いているかと接続名を確認します。対象のAPEXリリースが分かれば、手順9の編集とDB接続なしの定義検査まではClaude Codeに依頼できます。 |
| 定義検査が失敗した | エラーに出たファイル名・行と、選んだ教材の版を確認します。検査が通ってから取り込みます。 |
| GitHubへのプッシュやPR作成ができない | Claude Codeに、認証エラーと送信先を表示して止めるよう伝えます。PRの代わりに手元で確認するときは、未コミットなら `git diff HEAD -- pages/p00001-home.apx`、コミット済みなら `git diff main...HEAD -- pages/p00001-home.apx` の表示を依頼します。 |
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
