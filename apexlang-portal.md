# Oracle APEXlang ハンズオン｜申請ポータル

お客様のご担当者1名が、自分のPCの **Claude Code** に指示を貼り、SQLclやGitのコマンドを実行してもらいます。ブラウザーでのAPEX設定・GitHubのサインイン・PR作成は、ご自身で進めます。

![実習は3段階。手順1〜4でPC・APEXを設定してSQLclで接続、手順5〜8で変更前のアプリとGitHubのmainを準備、手順9〜11で見出しを変更して同じアプリへの反映とPRの1行差分を確認](images/apexlang-portal/workshop-roadmap.png)

**ゴール**　同じ実行URLに「申請一覧（演習）」とデモデータ4件が表示され、プルリクエスト（PR）で見出し1行の差分を確認できること。

[演習キットをダウンロード（ZIP）](downloads/apexlang-portal-kit.zip?raw=true)

ZIPには、申請ポータルのアプリ定義と、デモデータ4件を用意する `seed.sql` が入っています。ウォレットZIPは、手順2で演習用ADBの画面から用意します。

最初に手順書、OCIコンソール、GitHubをブラウザーで開きます。Claude Codeは **操作PC上のローカルセッション** で使い、同じ会話に上から順に指示を貼ります。認証が必要な画面ではご自身で入力し、パスワードやトークンはチャットに貼りません。データ投入・取り込み・プッシュの前に、Claude Codeが表示した対象とコマンドを確認して実行を指示します。コマンドの許可画面が出たら、対象と操作を確認して許可します。

既に設定済みの手順は、末尾の **「次へ進む目安」** を確認してから次に進みます。

## 実習環境を準備する

### 手順1｜演習キットを開く

**この手順でできること**　操作PCに演習フォルダができ、Claude Codeから教材とJava・SQLcl・Gitを使えるか確認できます。

**自分で開く画面**　冒頭からダウンロードした `apexlang-portal-kit.zip` を展開します。Claude Codeで、展開した `apexlang-portal-kit` フォルダを開きます。直下に `seed.sql`、`apex-26.1/`、`apex-26.2/` が並んでいます。

**Claude Codeに貼る**

```text
今開いている作業フォルダを表示して。seed.sql と apex-26.1/、apex-26.2/ があるか確認し、
java -version、sql -version、git --version の結果をまとめて。
Javaは17または21、SQLclは26.3.0以上か確認して。条件を満たさないか、
必要なコマンドが見つからない場合は、該当する項目を教えて止めて。
Oracleの apex と db のスキルを参照できるかも確認して。
スキルが見つからなければ、その旨だけ教えて。今回の手順書に沿って進めます。

以降はこの演習フォルダと、私が指定する演習用ADB・非公開GitHubリポジトリだけを使って。
接続先が違う、認証入力が必要、またはコマンドが失敗した場合は止めて状況を教えて。
パスワードやトークンはチャットで求めないで。DBへの書き込みとプッシュは、
対象とコマンドを表示し、私がその操作を指示してから行って。
手順4で「SQLclはコマンド表示のみ」と伝えたら、DB操作は1工程ずつ
SQL> に貼るコマンドを表示し、私が結果を返すまで待って。
この手順は確認だけ。ファイルの編集やDB・GitHubへの変更はまだ行わないで。
```

**次へ進む目安**　Claude Codeが演習フォルダと教材の中身、Git・Java・SQLclのバージョンを表示する。Javaは17または21、SQLclは26.3.0以上を使います。コマンドが見つからないか、バージョンが条件を満たさない場合は、設定を直して同じ指示を貼り直します。

### 手順2｜演習用ADBと配置先を決める

**この手順でできること**　既に用意した演習用ADBを特定し、接続情報と、アプリの配置に使う名前・IDを手元にそろえます。

**ブラウザー｜OCIコンソール → Oracle AI Database → Autonomous AI Database（ADB）**

1. リージョンとコンパートメントを選び、演習用ADBの名前と状態を確認します。作業先が組織で承認された演習用ADBで、利用可能な状態であることを確かめます。
2. 詳細画面の **Database connection（データベース接続）** を開きます。SQLclで使う方式を確認し、mTLSならウォレットZIPとTNS名、TLSなら接続文字列を手元に用意します。
3. 演習用ワークスペース・解析スキーマ・アプリID・別名を控えます。例は `TRAINING_WS`、`TRAINING_SCHEMA`、`9100`、`training-portal` です。既に演習用アプリがある場合は、そのIDと別名を使います。初回配置の空き確認は手順6で行います。

**次へ進む目安**　対象ADBの詳細画面が開き、接続方式と演習用ワークスペース・解析スキーマの組み合わせを確認できる。対象ADBを特定できない場合は、準備した環境を確認してから進む。

### 手順3｜APEXの作業場所とログインを用意する

**この手順でできること**　アプリを置くワークスペースと、デモデータを置く解析スキーマを関連付けます。演習用の実行ユーザーでアプリにサインインできるようにします。用意済みなら設定を照合します。

**ブラウザー｜対象ADBのAPEXインスタンスから「Launch APEX（APEXの起動）」**

1. APEXのサインイン画面で **Administration Services（管理サービス）** を開きます。ADBの管理者認証を使う画面では、対象ADBの `ADMIN` パスワードで管理サービスに入ります。
2. 演習用ワークスペースがなければ **Create Workspace（ワークスペースの作成）** を開きます。既存の演習用DBユーザーを使う場合は **Existing Schema** を選び、**Database User** と **Workspace Name** に手順2の値を入力します。新しい解析スキーマも必要なら **New Schema** で演習用DBユーザーを用意します。フォームにワークスペース・ユーザー名とパスワードがあれば、App Builderにサインインする管理者の値を設定します。
3. **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** を開き、対象の **Workspace** と **Schema** が同じ行にあることを確認します。既に用意されているワークスペースも同じように確認します。

   ![ワークスペースに解析スキーマを割り当てた状態の例。設定時は自分の演習用ワークスペースと解析スキーマの組み合わせを確認する](images/apexlang-setup/admin-workspace-schema.png)

4. 別タブで通常のAPEXサインイン画面を開き、演習ワークスペースに入れる管理者または開発者の資格情報でサインインします。**Workspace** の入力欄があれば演習用の名前を指定し、**App Builder** が表示されることを確認します。
5. 実行用ユーザーがなければ、ワークスペース管理者で **Administration → Manage Users and Groups → Create User** を開きます。演習ワークスペースに実行用ユーザーを登録し、管理者・開発者は両方オフ、アカウントは **Unlocked（ロック解除済み）** にします。実際のアプリへのサインインは手順6で確認します。

   ![実行用ユーザーの登録例。管理者ユーザーと開発者ユーザーを両方「いいえ」にすると、実行用のEnd Userになる](images/apexlang-setup/admin-runtime-user-ready.png)

**次へ進む目安**　管理サービスで正しいスキーマの割り当てが見え、通常のAPEX画面で **App Builder** が開く。演習用ワークスペースに実行用ユーザーが登録されている。

### 手順4｜SQLclで演習用ADBに接続する

**この手順でできること**　Claude Codeから演習用のDB・スキーマを照合し、後で使うAPEXのバージョンを確認できます。接続名がなければ、手元のターミナルで初回ログインします。

パスワード入力なしで使えるSQLclの接続名が分かる場合は、下の指示を貼ります。Claude Codeが操作PC上でSQLclを起動し、接続先を照合します。接続名が分からない、`Unknown connection` が出る、またはパスワード入力を求められる場合は、下の **「自分の画面でSQLclにログインする」** を開きます。

**Claude Codeに貼る**　`〈 〉` に演習用の設定値を入れます。ADBの識別値が分からなければ「未確認」と入力します。

```text
私の操作PCに登録済みの SQLcl 接続名「〈演習用接続名〉」を使って。
新しいSQLclで sql -L -name を使って。照合用のSQLは一時ファイルにして渡して。
DB_UNIQUE_NAME、USER、CURRENT_SCHEMA と apex_release の VERSION_NO を読み取り、
結果を表示して。演習用の値と一致したら「手順5へ進めます」と伝えて止めて。
対象ADBの DB_UNIQUE_NAME は「〈分かる場合は記入〉」、USERとCURRENT_SCHEMAは
「〈演習用の解析スキーマ〉」を想定しています。
ADBの識別値が未確認なら、結果を表示して私の照合を待って。
接続名が見つからない、認証入力が必要、または値が違う場合は止めて。
別の接続は試さず、表示されたエラーと「手順4で自分の画面からログイン」を案内して。
```

**次へ進む目安**　接続したADB、DBユーザー、解析スキーマが演習用と一致し、`VERSION_NO` を確認できる。ADBの識別値が分からない場合は、対象ADBの **Database Actions → SQL** で `select sys_context('USERENV','DB_UNIQUE_NAME') from dual;` を実行して照合します。一致を確認してから手順5に進みます。

<details>
<summary>自分の画面でSQLclにログインする</summary>

1. 操作PCで、ご自身が入力できる **ターミナル** を開き、`sql /nolog` を入力します。エディターのターミナルや、普段使うターミナルの別タブでも構いません。Claude Codeと同じ実行環境・OSユーザーで、手順1で確認したSQLclを使います。`sql` が見つからない場合は、エラー文をClaude Codeに伝え、そのターミナルに貼れる起動コマンドを表示してもらいます。
2. **`SQL>`** が出たら、手順2で用意した接続方式に合うコマンドを1つ選び、演習用の値に置き換えて貼ります。下の例は、組織でSQLclへのパスワード保存が許可されている場合に使います。`workshop-portal` は今回の接続名です。同じ名前を使っている場合は、今回用に別の名前を指定します。

   ```sql
   -- mTLS。ウォレットZIPのフルパス、DBユーザー、TNS名を指定
   connect -save workshop-portal -savepwd -cloudconfig "/dir/wallet.zip" USER@TNS
   ```

   ```sql
   -- TLS。Database connectionでコピーした接続文字列全体を指定
   connect -save workshop-portal -savepwd USER@"(description=...)"
   ```

   **パスワードを保存できない場合**　選んだコマンドから `-save workshop-portal -savepwd` を削って入力します。

3. **`Password?`** が出たら、演習用のDBユーザーのパスワードを入力します。**`Connected.`** が出たら、次のどちらかで手順4の確認を終えます。接続エラーが出た場合は、手順2の接続先と演習用DBユーザーを確認します。

   - **保存した場合**　Claude Codeの会話に戻ります。この手順の **「Claude Codeに貼る」** の `〈演習用接続名〉` を `workshop-portal` または今回指定した名前に置き換えて貼ります。Claude Codeが新しいSQLclで接続先を照合し、**「手順5へ進めます」** と表示したら、手順5の指示を貼ります。Claude Codeで再びパスワード入力を求められる場合は、ログイン済みの画面を使って下の方法で進めます。
   - **画面でログインしたまま進める場合**　同じ `SQL>` に次の照合用SQLを貼ります。

     ```sql
     select sys_context('USERENV','DB_UNIQUE_NAME') as db_unique_name,
            user as db_user,
            sys_context('USERENV','CURRENT_SCHEMA') as current_schema
     from dual;
     select version_no from apex_release;
     ```

     演習用の値と一致したら、Claude Codeに「**SQLclはコマンド表示のみ。手順4の確認結果は以下のとおりです。**」と伝え、`DB_UNIQUE_NAME`、`DB_USER`、`CURRENT_SCHEMA`、`VERSION_NO` の結果を貼ります。**SQLclの画面は開いたまま**にして、手順5へ進みます。

</details>

## 変更前の状態をそろえる

### 手順5｜デモデータ4件を用意する

**この手順でできること**　演習用スキーマに申請一覧の表 `APEXLANG_PORTAL_REQUESTS` ができ、北支店・西支店のデモデータが各2件入ります。実行前にClaude Codeが対象とスクリプトを表示します。

**Claude Codeに貼る**

```text
手順4で選んだ方法で、DBと接続ユーザー・解析スキーマを再確認して。
確認には手順4と同じ SYS_CONTEXT、USER、apex_release の照合用SQLを使って。
手順1で開いた演習フォルダ直下の seed.sql を読み、フルパスと
第1引数の演習用スキーマ名、第2引数の DB_UNIQUE_NAME を表示して。
ファイルや対象を確認できなければ止めて。
私が「デモデータを入れて」と返したら、その演習用スキーマで seed.sql を実行して。
対象の不一致や、同名表・権限のエラーが出たら止めて。結果の支店別件数を表示して。

「SQLclはコマンド表示のみ」の場合は、再確認のSQLを表示し、私が結果を返すまで待って。
私が「デモデータを入れて」と返したら、SQL> に貼る @ のコマンドを、
フルパス・スキーマ名・DB_UNIQUE_NAME を入れて表示して。SQLclの操作は私が行います。
```

**ご自身のSQLclで実行する場合**　Claude Codeが示した `@"seed.sqlのフルパス" スキーマ名 DB_UNIQUE_NAME` を、照合済みの `SQL>` に貼ります。表示された支店別件数をClaude Codeに返します。

**次へ進む目安**　`BRANCH_NAME` と `REQUEST_COUNT` が出て、北支店・西支店が各2件と表示される。

### 手順6｜変更前のアプリを配置し、申請一覧を開く

**この手順でできること**　Claude Codeにアプリ定義を検査させ、指定したワークスペースに配置します。ブラウザーで変更前の「申請一覧」と4件を表示できます。このときのアプリIDとURLを手順10でも使います。

**自分で開く画面**　初回配置では、管理サービスの **Manage Workspaces → Manage Applications → Application Attributes** で、アプリIDがインスタンス全体で未使用、別名が演習ワークスペースで未使用であることを確認します。このZIPで既に配置した変更前の演習用アプリがあれば、配置先をClaude Codeに伝え、下の **ブラウザーでの確認** へ進みます。別の教材で配置したアプリがある場合は、今回用に空いているIDと別名を使います。

**Claude Codeに貼る**

```text
手順4で確認したAPEXリリースに合う教材フォルダ
（apex-26.1 または apex-26.2）を選んで apex validate を実行して。
どちらにも当てはまらなければ、APEXリリースを表示して止めて。
使用するフォルダと次の配置先、検査結果を見せて、取り込み前に止めて。

ワークスペース：〈確認済みのワークスペース〉
解析スキーマ：〈確認済みの解析スキーマ〉
アプリID：〈空き確認済みのID〉
別名：〈空き確認済みの別名〉

Validation successful. が出て、私が「このアプリIDに取り込んで」と返したら、
手順4で選んだ方法で接続先を再確認してから、apex import の
-input、-workspace、-schema、-id、-alias を明示し、指定先に取り込んで。
表示されたワークスペース・アプリIDと結果を教えて。

「SQLclはコマンド表示のみ」の場合は、検査はローカルで実行して。
DBの確認と取り込みは、私の SQL> に貼るコマンドを1工程ずつ表示し、結果を待って。
ファイルやフォルダはフルパスで指定して。
```

**ブラウザーでの確認**　**Import successful.** と対象IDを見たら、App Builderの演習ワークスペースを更新します。同じIDのアプリを開いて **Run Application（アプリケーションの実行）** を押し、手順3の実行用APEXユーザーでサインインします。別のユーザーで開いた場合は、アプリのユーザー名メニューの **Sign Out** から入り直します。

**次へ進む目安**　**「申請一覧」** とデモデータ4件が表示される。実行タブを開いたままにするか、実行URLを控える。

### 手順7｜GitHubに演習用の保存先を用意する

**この手順でできること**　変更前の定義と作業ブランチを保存する非公開リポジトリが使えるようになり、Claude Codeに渡すHTTPS URLが分かります。

**ブラウザー｜GitHubの右上の「＋」→ New repository**

1. **演習用リポジトリが未作成の場合**は、**Owner** に演習用の組織、**Repository name** に演習用の名前を選び、**Private** にします。空から用意する場合は、README、`.gitignore`、ライセンスの自動追加を選ばず、**Create repository** を押します。
2. 作成済みの演習用リポジトリを使う場合は、そのページを開いて **組織名・リポジトリ名・Private表示** を確認します。ファイル欄で、空のリポジトリか、演習用の `main` があるかを見分けます。
3. 空の場合は **Quick setup**、登録済みの場合は **Code → HTTPS** でURLをコピーします。空の場合に `main` へプッシュできるか、作業ブランチをプッシュしてPRを作れるかを確認します。組織のルールで `main` を初期化できない場合は、組織の手順でベース版を入れてから進みます。

**次へ進む目安**　対象の非公開リポジトリを開け、HTTPSのURLが分かる。空か教材が登録済みかを見分け、手順8の指示に進む。

### 手順8｜変更前のアプリ定義を `main` にそろえる

**この手順でできること**　GitHubの `main` に変更前の基準ができ、PCに作業用フォルダがそろいます。最後にPRでこの基準と比較します。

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
取り込み対象のアプリ定義一式を、手順6で選んだこのZIPの教材と比較して。
一致しない場合は、違うファイルを表示して止めて。
この場合、初回コミットとプッシュは行わないで。

どちらの場合も、次に使う作業フォルダのパスと git status --short の結果を教えて。
```

Gitの認証画面が出たら、演習に使う組織のアカウントでご自身がサインインします。認証エラーが続く場合は、Claude Codeのエラー表示で操作を止めます。

**次へ進む目安**　ブラウザーのGitHubで `main` に `application.apx` が表示され、Claude Codeが示した作業フォルダに未コミットの変更がない。

## 申請ポータルを変更する

### 手順9｜作業ブランチで見出しを1行変える

**この手順でできること**　PCに作業ブランチができ、アプリ定義の見出しが「申請一覧（演習）」に変わります。Claude Codeが変更したファイル名と1行の差分を表示します。

**Claude Codeに貼る**

```text
手順8で確認した作業フォルダを使って。main から workshop/request-list-title を作成して。
pages/p00001-home.apx の requests リージョンの title を
「申請一覧」から「申請一覧（演習）」に変更して。変更はこの1行だけ。
git status --short と git diff で、ファイル名と差分を表示して。
取り込み、コミット、プッシュの前に止めて。
```

**次へ進む目安**　`workshop/request-list-title` で、`pages/p00001-home.apx` のリージョンの `title` が1行だけ変わっている。差分の確認はご自身で行う。

### 手順10｜同じアプリに取り込み、画面を更新する

**この手順でできること**　手順6と同じアプリIDに変更を反映します。同じURLで新しい見出しが表示され、デモデータ4件も確認できます。

![申請一覧の変更前後の画面例。同じアプリIDと別名で取り込み、同じURLを更新すると見出しが「申請一覧（演習）」に変わり、デモデータ4件は同じ](images/apexlang-portal/same-apex-app-before-after.png)

**Claude Codeに貼る**

```text
手順9で実際に編集したフォルダをSQLclの入力に使って。
手順4で選んだ方法でDBと解析スキーマを再確認して。
手順6の配置先が分からなければ私に聞いて。編集したフォルダで apex validate を実行して。
フォルダ、ワークスペース、解析スキーマ、アプリID、別名、検査結果を見せて止めて。

Validation successful. が出て、私が「同じアプリIDに取り込んで」と返したら、
apex import の -input、-workspace、-schema、-id、-alias を明示し、
手順6と同じワークスペース・解析スキーマ・アプリID・別名で取り込んで。
対象やファイルが違ったら止めて。取り込んだアプリIDと結果を表示して。

「SQLclはコマンド表示のみ」の場合は、検査はローカルで実行して。
DBの確認と取り込みは、私の SQL> に貼るコマンドを1工程ずつ表示し、結果を待って。
ファイルやフォルダはフルパスで指定して。
```

**次へ進む目安**　**Import successful.** と同じIDが返り、手順6と同じ実行URLを再読み込みすると **「申請一覧（演習）」** と4件が表示される。変更からの所要時間と手直しした箇所を控える。

### 手順11｜GitHubのPRで1行の差分を確認する

**この手順でできること**　GitHubに作業ブランチとPRができ、`main` と比べてどの行を変えたかを確認できます。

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

マージやGitHub Actionsからの配備は勉強会で扱います。

## 接続や権限で進めない場合

| 状況 | 先に確認すること |
| --- | --- |
| 保存済みの接続が見つからない・認証入力が必要 | 手順4の **「自分の画面でSQLclにログインする」** を開きます。 |
| 自分の画面でもADBに接続できない | 手順2の接続先と認証方式を見直します。対象のAPEXリリースが分かれば、教材のコピーを使った見出しの編集と定義検査をローカルで試せます。 |
| 定義検査が失敗した | エラーに出たファイル名・行と、教材フォルダがAPEXリリースに合っているかを確認します。検査が通ってから取り込みます。 |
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
