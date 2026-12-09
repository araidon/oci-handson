# Oracle APEXlang ハンズオン｜申請ポータル

**Claude CodeまたはCodex** で、申請ポータルの見出しを1行変えます。本編ではOracle APEXで画面を更新し、GitHubのプルリクエスト（PR）で変更した1行を確認します。

[手順1 作業フォルダを作る](#手順1作業フォルダを作って演習キットを開く)

## 実習の全体像

![実習は3段階。手順1〜4でPC・APEXを設定してSQLclで接続、手順5〜8で変更前のアプリとGitHubのmainを準備、手順9〜11で見出しを変更して同じアプリへの反映とPRの1行差分を確認](images/apexlang-portal/workshop-roadmap.png)

<details>
<summary>全体図を開く｜PC・SQLcl・ADB・GitHubのつながり</summary>

![AのAIエージェントが手元の app フォルダの定義を編集し、BのSQLclからCのOCIにある演習用ADBに配置する。EのブラウザーでAPEXの実行URLを開き、GitでDのGitHub非公開リポジトリへ変更を送る](images/apexlang-portal/workshop-environment.png)

</details>

各手順の **場所** は、全体図のA〜Eに対応します。設定済みの手順は、末尾の **次へ進む目安** から確認できます。

<details>
<summary>指示の貼り方と実行前の確認</summary>

指示の `〈 〉` に手元で確認した値を入れ、AIエージェントに貼ります。認証はご自身の画面で行い、パスワードやトークンはチャットに貼りません。データ投入・取り込み・プッシュは、AIエージェントが表示した対象とコマンドを確認したうえで指示します。

</details>

## 実習環境を準備する

### 手順1｜作業フォルダを作って演習キットを開く

**場所**　A 作業フォルダ → Claude Code または Codex

![ZIPを展開し、apexlang-portal-kitの中のappを開く。application.apxが目印。隣のseed.sqlは手順5で使う](images/apexlang-portal/open-app-folder.png)

1. Finderまたはエクスプローラーで、空の `apexlang-workshop` フォルダを作ります。
2. [演習キットをダウンロード（ZIP）](downloads/apexlang-portal-kit.zip)します。GitHubのファイル画面が開いたら **Download raw file** を押します。ZIPを作業フォルダに移し、そこで展開します。
3. `apexlang-portal-kit/app` をClaude CodeまたはCodexで開き、新しいチャットを作ります。直下の `application.apx` が目印です。

**次へ進む目安**　`app` が開いたら、下から一つ選びます。手元で見出しを変えるだけなら、ADBやGitHubの準備は不要です。

<a name="pcだけで見出しの変更を試す"></a>
<details>
<summary><strong>PCだけで見出しを変更</strong></summary>

`app` を開いたチャットに貼ります。変更前と変更後の見出しが1行ずつ表示されたら完了です。

```text
このPCで、申請一覧の見出しを1行だけ変えてみたいです。

- 今開いている app の直下に application.apx があることを確認してください。
  見つからない場合は、開くべきフォルダを教えて止めてください。
- pages/p00001-home.apx を開き、requests リージョンの
  title を「申請一覧」から「申請一覧（演習）」に変えてください。
- 変更したファイル名と、変更前後の1行を見せてください。

DBへの接続やGitHubへの送信は行わず、結果を見せて止めてください。
```

あとで初回配置から試す場合は、ZIPを別の場所に展開して手順1から始めます。

</details>

<details>
<summary><strong>APEXに配置し、GitHubで変更を確認する</strong></summary>

- **ADB**　演習用の管理サービスとApp Builderが開き、その環境で同じ教材の [取り込みを確認済み](#取り込みの動作確認) であること。
- **GitHub**　演習用の非公開リポジトリで、作業ブランチを送信してプルリクエストを作れること。

次の指示を `app` のチャットに貼ります。Java 17または21、SQLcl 26.3.0以上、Gitがそろったら、[手順2｜演習用ADBと配置先を決める](#手順2演習用adbと配置先を決める) へ進みます。

```text
このPCでハンズオンを始められるか、確認してください。

- 今開いている app フォルダの場所を教えてください。直下に application.apx、
  .apex/apexlang.json、pages があり、1つ上に seed.sql があることを確認してください。
- java -version、sql -version、git --version を実行し、結果をまとめてください。
  Javaは17か21、SQLclは26.3.0以上が必要です。

不足しているファイルやコマンド、条件を満たさないバージョンがあれば教えてください。
今回は確認だけです。インストール・ファイル編集・DB接続は行わず、
結果を見せて止めてください。
```

</details>

---

### 手順2｜演習用ADBと配置先を決める

**場所**　C OCI（演習用ADB）

**ここでそろえるもの**　演習用ADBの接続情報と、アプリの配置先。

**ブラウザー｜OCIコンソール → Oracle AI Database → Autonomous AI Database（ADB）**

1. リージョンとコンパートメントを選び、演習用ADBの名前と状態を確認します。作業先が組織で承認された演習用ADBで、利用可能な状態であることを確かめます。
2. 詳細画面の **Database connection（データベース接続）** を開きます。SQLclで使う方式を確認し、mTLSならウォレットZIPとTNS名、TLSなら接続文字列を手元に用意します。ウォレットZIPは教材やGitの作業フォルダの外に保存します。
3. 演習用ワークスペース、解析スキーマ、アプリID、別名を控えます。例は `TRAINING_WS`、`TRAINING_SCHEMA`、`9100`、`training-portal` です。SQLclに入るときは、解析スキーマと同じ名前の演習用DBユーザーを使います。初回配置の空き確認は手順6で行います。

**次へ進む目安**　対象ADBの詳細画面が開き、接続方式と演習用ワークスペース・解析スキーマの組み合わせを確認できる。対象ADBを特定できない場合は、準備した環境を確認してから進む。

---

### 手順3｜APEXの作業場所とログインを用意する

**場所**　C OCI（Oracle APEX）

**ここで確認すること**　ワークスペースと解析スキーマの組み合わせ。アプリに入る実行用ユーザーも確認します。

**ブラウザー｜対象ADBのAPEXインスタンスから「Launch APEX（APEXの起動）」**

1. APEXのサインイン画面で **Administration Services（管理サービス）** を開きます。ADBの管理者認証を使う画面では、対象ADBの `ADMIN` パスワードで管理サービスに入ります。
2. 演習用ワークスペースがなければ **Create Workspace（ワークスペースの作成）** を開きます。既存の演習用DBユーザーを使う場合は **Existing Schema** を選び、**Database User** と **Workspace Name** に手順2の値を入力します。新しい解析スキーマも必要なら **New Schema** で演習用DBユーザーを用意します。フォームにワークスペース・ユーザー名とパスワードがあれば、App Builderにサインインする管理者の値を設定します。
3. **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** を開き、対象の **Workspace** と **Schema** が同じ行にあることを確認します。既に用意されているワークスペースも同じように確認します。

   ![ワークスペースに解析スキーマを割り当てた状態の例。設定時は自分の演習用ワークスペースと解析スキーマの組み合わせを確認する](images/apexlang-setup/admin-workspace-schema.png)

4. 別タブで通常のAPEXサインイン画面を開き、演習ワークスペースに入れる管理者または開発者の資格情報でサインインします。**Workspace** の入力欄があれば演習用の名前を指定し、**App Builder** が表示されることを確認します。
5. 実行用ユーザーがなければ、ワークスペース管理者で **Administration → Manage Users and Groups → Create User** を開きます。演習ワークスペースに実行用ユーザーを登録し、管理者・開発者は両方オフ、アカウントは **Unlocked（ロック解除済み）** にします。実際のアプリへのサインインは手順6で確認します。

   ![実行用ユーザーの登録例。管理者ユーザーと開発者ユーザーを両方「いいえ」にすると、実行用のEnd Userになる](images/apexlang-setup/admin-runtime-user-ready.png)

**次へ進む目安**　管理サービスで正しいスキーマの割り当てが見え、通常のAPEX画面で **App Builder** が開く。演習用ワークスペースに実行用ユーザーが登録されている。

---

### 手順4｜SQLclで演習用ADBに接続する

**場所**　B SQLcl → C OCI（DB接続）

**ここで確認すること**　SQLclの接続先と、演習用のDB・スキーマ・APEXのリリース。

![接続が未登録ならAIエージェントから手元のSQLclへ移り、Password? に本人が入力する。接続名を保存できたらAIエージェントに戻り、演習用DBとスキーマを照合する例](images/apexlang-portal/sqlcl-handoff.png)

- **保存済みの接続名が使える** → **貼り付ける指示** を開きます。
- **接続名がない・使えない・パスワード入力が必要** → **自分の画面でSQLclにログインする** を開きます。

<details>
<summary><strong>貼り付ける指示｜保存済み接続を照合</strong></summary>

演習用の接続名、ADBの識別値、スキーマ名を入れます。

```text
演習用ADBに正しく接続できるか、確認してください。

使う情報（値が入っていない欄は先に聞いてください）
- SQLclの接続名 = 〈演習用の接続名〉
- 対象ADBの DB_UNIQUE_NAME = 〈識別値。分からなければ「未確認」〉
- DBユーザーと解析スキーマ = 〈演習用の解析スキーマ名〉

1. 新しいSQLclを sql -L -name で起動し、指定した接続名だけを使ってください。
2. 照合するSQLは一時ファイルで渡してください。DB_UNIQUE_NAME、USER、
   CURRENT_SCHEMA、apex_release の VERSION_NO を読み取り、表で見せてください。
3. 一致したら「手順5へ進めます」と伝えて止めてください。
   DB_UNIQUE_NAME が未確認なら、取得した値を示し、私が照合するまで待ってください。

接続が見つからない、パスワード入力が必要、または値が違う場合は止めてください。
別の接続は試さず、理由と、私の画面でSQLclにログインする手順を案内してください。
```

</details>

<details>
<summary>自分の画面でSQLclにログインする</summary>

1. 操作PCで、ご自身が入力できる **ターミナル** を開き、`sql /nolog` を入力します。エディターのターミナルや、普段使うターミナルの別タブでも構いません。AIエージェントと同じ実行環境・OSユーザーで、手順1で確認したSQLclを使います。`sql` が見つからない場合は、エラー文をAIエージェントに伝え、そのターミナルに貼れる起動コマンドを表示してもらいます。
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

   - **保存した場合**　AIエージェントに戻り、この手順の **「貼り付ける指示｜保存済み接続を照合」** にある `〈演習用の接続名〉` を、保存した名前に置き換えて貼ります。再接続して **「手順5へ進めます」** と表示されたら、手順5の指示を貼ります。再びパスワード入力を求められた場合は、下の方法で進めます。
   - **画面でログインしたまま進める場合**　同じ `SQL>` に次の照合用SQLを貼ります。

     ```sql
     select sys_context('USERENV','DB_UNIQUE_NAME') as db_unique_name,
            user as db_user,
            sys_context('USERENV','CURRENT_SCHEMA') as current_schema
     from dual;
     select version_no from apex_release;
     ```

     ADBの識別値が分からない場合は、下の **ADBの識別値が分からない場合** を開いて照合します。一致したら、`DB_UNIQUE_NAME`、`DB_USER`、`CURRENT_SCHEMA`、`VERSION_NO` を控えます。**SQLclの画面は開いたまま**にし、手順5の指示では接続名に「表示のみ」と記入します。

</details>

**次へ進む目安**　演習用ADBとスキーマへの接続を確認し、`DB_UNIQUE_NAME`、DBユーザー、解析スキーマ、`VERSION_NO` を控えます。接続確認までの予行はここで終えます。データを入れる場合は手順5に進みます。

<details>
<summary>ADBの識別値が分からない場合</summary>

対象ADBの **Database Actions → SQL** を開き、`select sys_context('USERENV','DB_UNIQUE_NAME') from dual;` を実行します。表示された値がSQLclで取得した値と一致することを確認します。

</details>

---

## 変更前の状態をそろえる

### 手順5｜デモデータ4件を用意する

**場所**　B SQLcl → C OCI（解析スキーマ）

**ここで作るもの**　演習用スキーマの申請一覧表と、北支店・西支店のデモデータ各2件。

![演習用DBと解析スキーマを照合した後にseed.sqlを実行し、北支店と西支店が各2件であることをSQLclで確認する](images/apexlang-portal/seed-result.png)

<details>
<summary><strong>貼り付ける指示｜デモデータ4件を準備</strong></summary>

```text
演習用DBにデモデータ4件を入れる準備をしてください。

使う情報（値が入っていない欄は先に聞いてください）
- 教材フォルダ = 〈app の1つ上にある、seed.sql が入った apexlang-portal-kit のフルパス〉
- SQLclの接続名 = 〈演習用の接続名。自分でSQLclを操作する場合は「表示のみ」〉
- 対象ADBの DB_UNIQUE_NAME = 〈照合済みの識別値〉
- DBユーザーと解析スキーマ = 〈演習用の解析スキーマ名〉

1. DB_UNIQUE_NAME、USER、CURRENT_SCHEMA を読み取り、指定した値と比べてください。
2. 教材フォルダ直下の seed.sql を読んでください。保存済み接続を使う場合は、
   実行するコマンドを見せてください。
   第1引数は解析スキーマ名、第2引数は DB_UNIQUE_NAME です。
3. 値が一致し、私が「デモデータを入れて」と返したら実行してください。
   終わったら支店別の件数を教えてください。

「表示のみ」の場合、最初に表示するのは照合用SQLだけです。
照合結果が一致し、私が「デモデータを入れて」と返したら @ コマンドを表示してください。
SQL> での実行とパスワード入力は私が行います。
照合結果やファイルが違う場合、またはSQL実行でエラーが出た場合は止めてください。
```

</details>

**ご自身のSQLclで実行する場合**　AIエージェントが示した `@"seed.sqlのフルパス" スキーマ名 DB_UNIQUE_NAME` を、照合済みの `SQL>` に貼ります。表示された支店別件数をAIエージェントに返します。

**次へ進む目安**　`BRANCH_NAME` と `REQUEST_COUNT` が出て、北支店・西支店が各2件と表示される。

---

### 手順6｜変更前のアプリを配置し、申請一覧を開く

**場所**　B SQLcl → C Oracle APEX → E ブラウザー

**ここで見る画面**　ブラウザーの「申請一覧」とデモデータ4件。配置したアプリIDとURLは手順10でも使います。

![app の定義をSQLclでローカル検査し、承認後にOracle APEXの指定アプリIDに配置する。ブラウザーの申請一覧でデモデータ4件を確認する](images/apexlang-portal/initial-placement.png)

手順1で開いた `app` を使います。手順4で確認したAPEXリリースが、実習前の動作確認で取り込めたリリースであることを確かめてから進みます。

**自分で開く画面**　APEX管理サービスの **Manage Workspaces → Manage Applications → Application Attributes**。

- **アプリID**　ワークスペースの絞り込みを解除し、使うIDが一覧にないことを確認します。
- **別名**　演習ワークスペースの一覧で、使う別名が空いていることを確認します。
- **配置済みの場合**　このZIPの変更前アプリなら、配置先をAIエージェントに伝え、下の **ブラウザーでの確認** へ進みます。別の教材のアプリがある場合は、新しいIDと別名を選びます。

<details>
<summary><strong>貼り付ける指示｜変更前のアプリを配置</strong></summary>

```text
変更前の申請ポータルを、演習用のAPEXへ初めて配置したいです。

使う情報（値が入っていない欄は先に聞いてください）
- アプリ定義のフォルダ = 〈application.apx がある app フォルダのフルパス〉
- SQLclの接続名 = 〈演習用の接続名。自分でSQLclを操作する場合は「表示のみ」〉
- 対象ADBの DB_UNIQUE_NAME = 〈照合済みの識別値〉
- 取り込みを確認済みの対象APEXリリース = 〈今回の対象環境の VERSION_NO〉
- 配置先 = 〈ワークスペース名〉 / 〈解析スキーマ名〉
- 初回配置に使う空きアプリIDと別名 = 〈ID〉 / 〈別名〉

1. 指定したフォルダを apex validate で検査してください。
   フォルダ・配置先・アプリID・別名と検査結果を見せてください。
2. Validation successful. が出たら、DB_UNIQUE_NAME が指定値と一致し、
   DBユーザーと CURRENT_SCHEMA がどちらも指定した解析スキーマ名か確認してください。
   APEXの VERSION_NO は、指定した対象APEXリリースと一致するか確認してください。
   .apex/apexlang.json の mmdVersion は表示だけにしてください。
   保存済み接続を使う場合は、照合結果と実行予定の apex import コマンドを
   見せて、返答を待ってください。
3. すべて一致し、私が「このアプリIDに取り込んで」と返したら、
   -input、-workspace、-schema、-id、-alias を明示して
   apex import してください。結果とアプリIDを教えてください。

「表示のみ」の場合も定義はローカルで検査してください。DB照合には
DB_UNIQUE_NAME、USER、CURRENT_SCHEMA、VERSION_NO を取得するSQLだけを表示してください。
私が SQL> で実行した結果を返すまで待ってください。
照合結果が一致したら、フルパス付きの取り込みコマンドを確認用に表示してください。
コマンドは実行せず、SQL> への入力は私が行います。
接続先や版が合わない、あるいは検査に失敗した場合は止めてください。
```

</details>

**ご自身のSQLclで実行する場合**　取り込みコマンドのフォルダ、ワークスペース、スキーマ、ID、別名を確認し、配置する場合は照合済みの `SQL>` に貼ります。

**ブラウザーでの確認**　**Import successful.** と対象IDを見たら、App Builderの演習ワークスペースを更新します。同じIDのアプリを開いて **Run Application（アプリケーションの実行）** を押し、手順3の実行用APEXユーザーでサインインします。別のユーザーで開いた場合は、アプリのユーザー名メニューの **Sign Out** から入り直します。

**次へ進む目安**　**「申請一覧」** とデモデータ4件が表示される。実行タブを開いたままにするか、実行URLを控える。

---

### 手順7｜GitHubに演習用の保存先を用意する

**場所**　D GitHub（非公開リポジトリ）

**ここで控えるもの**　演習用の非公開リポジトリのHTTPS URL。

![GitHubでPrivate表示とリポジトリ名を確かめ、空ならQuick setup、教材が登録済みならCodeからHTTPS URLを控える](images/apexlang-portal/github-repository.png)

**ブラウザー｜GitHubの右上の「＋」→ New repository**

1. **演習用リポジトリが未作成の場合**は、**Owner** に演習用の組織、**Repository name** に演習用の名前を選び、**Private** にします。空から用意する場合は、README、`.gitignore`、ライセンスの自動追加を選ばず、**Create repository** を押します。
2. 作成済みの演習用リポジトリを使う場合は、そのページを開いて **組織名・リポジトリ名・Private表示** を確認します。ファイル欄で、空のリポジトリか、演習用の `main` があるかを見分けます。
3. 空の場合は **Quick setup**、登録済みの場合は **Code → HTTPS** でURLをコピーします。空の場合に `main` へプッシュできるか、作業ブランチをプッシュしてPRを作れるかを確認します。組織のルールで `main` を初期化できない場合は、組織の手順でベース版を入れてから進みます。

**次へ進む目安**　対象の非公開リポジトリを開け、HTTPSのURLが分かる。空か教材が登録済みかを見分け、手順8の指示に進む。

---

### 手順8｜変更前のアプリ定義を `main` にそろえる

**場所**　A 作業フォルダ → D GitHub（main）

**ここで作るもの**　PRで比較する基準。変更前の定義をGitHubの `main` にそろえます。

<details>
<summary><strong>貼り付ける指示｜変更前の定義を main にそろえる</strong></summary>

手順7でコピーした実習用の非公開リポジトリのHTTPS URLを指定します。

```text
GitHubの main に、変更前のアプリ定義をそろえてください。

使う情報（値が入っていない欄は先に聞いてください）
- アプリ定義のフォルダ = 〈application.apx がある教材フォルダのフルパス〉
- 演習用の非公開リポジトリ = 〈HTTPS URL〉
- リポジトリの状態 = 〈空／教材登録済み〉

空の場合
- 指定したアプリ定義のフォルダで main を用意してください。
  別のGitリポジトリの中にある場合は止めてください。
- .apex、application.apx、deployments、page-groups.apx、pages、
  shared-components と、あれば supporting-objects だけをコミットしてください。
- コミットの内容と origin のプッシュ先を見せてください。
  私が「main に登録して」と返すまではプッシュせず、返答後に main を送ってください。

教材登録済みの場合
- 指定の非公開リポジトリの main を、教材とは別の場所に作る app フォルダへ
  クローンしてください。既にあるフォルダを使う必要があれば、作業前に聞いてください。
- 取り込み対象の定義一式を教材フォルダと比較してください。違うファイルがあれば、
  その名前を見せて止めてください。コミットとプッシュは不要です。

終わったら、次に開く作業フォルダのフルパスと git status --short を見せてください。
```

</details>

Gitの認証画面が出たら、演習で使うアカウントでご自身がサインインします。コミット時に名前やメールアドレスの設定を求められたら、演習で使う値を確認し、その作業フォルダだけに設定するようAIエージェントに依頼します。認証エラーが続く場合は、エラーと送信先を確認して止めます。

**次へ進む目安**　ブラウザーのGitHubで `main` に `application.apx` が表示され、AIエージェントが示した作業フォルダに未コミットの変更がない。

**次に開くフォルダ**　AIエージェントが示したフルパスを、Claude CodeまたはCodexで開きます。空のリポジトリから始めた場合は、手順1で開いた `app` をそのまま使います。登録済みの場合は、クローン先の `app` を開きます。`application.apx` が直下にあることを確認し、このフォルダで手順9〜11を進めます。

---

## 申請ポータルを変更する

### 手順9｜作業ブランチで見出しを1行変える

**場所**　A 作業フォルダ・AIエージェント

**ここで変えるもの**　作業ブランチの `title` 1行。「申請一覧」を「申請一覧（演習）」にします。

![変更するのはpages/p00001-home.apxのrequestsリージョンのtitleだけ。元の見出しと変更後の見出しを並べて表示](images/apexlang-portal/one-line-edit.png)

<details>
<summary><strong>貼り付ける指示｜見出しを1行変更</strong></summary>

```text
申請ポータルの表示見出しを1行だけ変えてください。

使う情報（値が入っていない欄は先に聞いてください）
- Gitの作業フォルダ = 〈main がある作業フォルダのフルパス〉
- 作業ブランチ = workshop/request-list-title
- 対象 = pages/p00001-home.apx の requests リージョンの title
- 変更 = 「申請一覧」から「申請一覧（演習）」へ

1. 指定したフォルダがGitのルートで、main にいて変更が残っていないことを確認し、
   作業ブランチを作ってください。条件が違う場合は理由を教えて止めてください。
2. 指定した title だけを変えてください。ファイル名と、
   git status --short、git diff を見せてください。

差分を私が確認します。取り込み・コミット・プッシュの前に止めてください。
```

</details>

**次へ進む目安**　`workshop/request-list-title` で、`pages/p00001-home.apx` のリージョンの `title` が1行だけ変わっている。差分の確認はご自身で行う。

---

### 手順10｜同じアプリに取り込み、画面を更新する

**場所**　B SQLcl → C Oracle APEX → E ブラウザー

**ここで見る画面**　手順6で開いたURLに、新しい見出しと同じ4件が表示されます。

![申請一覧の変更前後の画面例。同じアプリIDと別名で取り込み、同じURLを更新すると見出しが「申請一覧（演習）」に変わり、デモデータ4件は同じ](images/apexlang-portal/same-apex-app-before-after.png)

<details>
<summary><strong>貼り付ける指示｜同じアプリに取り込む</strong></summary>

```text
変更した見出しを、今ある演習用の申請ポータルに反映したいです。

使う情報（値が入っていない欄は先に聞いてください）
- 変更した定義のフォルダ = 〈編集済みの作業フォルダのフルパス〉
- SQLclの接続名 = 〈演習用の接続名。自分でSQLclを操作する場合は「表示のみ」〉
- 対象ADBの DB_UNIQUE_NAME = 〈照合済みの識別値〉
- 取り込みを確認済みの対象APEXリリース = 〈今回の対象環境の VERSION_NO〉
- 今あるアプリの配置先 = 〈ワークスペース名〉 / 〈解析スキーマ名〉
- 今あるアプリのIDと別名 = 〈ID〉 / 〈別名〉

1. 指定したフォルダを apex validate で検査してください。
   フォルダ・配置先・アプリID・別名と検査結果を見せてください。
2. Validation successful. が出たら、DB_UNIQUE_NAME が指定値と一致し、
   DBユーザーと CURRENT_SCHEMA がどちらも指定した解析スキーマ名か確認してください。
   APEXの VERSION_NO は、指定した対象APEXリリースと一致するか確認してください。
   .apex/apexlang.json の mmdVersion は表示だけにしてください。
   保存済み接続を使う場合は、照合結果と実行予定の apex import コマンドを
   見せて、返答を待ってください。
3. すべて一致し、私が「同じアプリIDに取り込んで」と返したら、
   -input、-workspace、-schema、-id、-alias を明示し、
   同じアプリIDと別名で apex import してください。結果とアプリIDを教えてください。

「表示のみ」の場合も定義はローカルで検査してください。DB照合には
DB_UNIQUE_NAME、USER、CURRENT_SCHEMA、VERSION_NO を取得するSQLだけを表示してください。
私が SQL> で実行した結果を返すまで待ってください。
照合結果が一致したら、フルパス付きの取り込みコマンドを確認用に表示してください。
コマンドは実行せず、SQL> への入力は私が行います。
対象やファイルが違う、あるいは検査に失敗した場合は止めてください。
```

</details>

**ご自身のSQLclで実行する場合**　取り込みコマンドのフォルダと、手順6と同じワークスペース、スキーマ、ID、別名を確認します。反映する場合は、照合済みの `SQL>` に貼ります。

**自分で開く画面**　**Import successful.** と手順6と同じIDを確認したら、手順6で開いた実行タブを再読み込みします。

**次へ進む目安**　同じURLに **「申請一覧（演習）」** と4件が表示される。変更からの所要時間と手直しした箇所を控える。

---

### 手順11｜GitHubのPRで1行の差分を確認する

**場所**　A 作業フォルダ → D GitHub（PRの差分）

**ここで見る画面**　PRの **Files changed**。変更された見出し1行を確認します。

![操作PCで見出しを変更し、実習用の非公開リポジトリに作業ブランチをプッシュ。プルリクエストのFiles changedでmainと比べ、見出し1行の差分を確認する流れ](images/apexlang-portal/private-repo-and-pr.png)

<details>
<summary><strong>貼り付ける指示｜作業ブランチの送信前に差分を確認</strong></summary>

```text
変更した1行を、PRで確認できるように作業ブランチを送ってください。

使う情報（値が入っていない欄は先に聞いてください）
- Gitの作業フォルダ = 〈編集済みの作業フォルダのフルパス〉
- プッシュ先 = 〈演習用の非公開リポジトリのHTTPS URL〉
- 作業ブランチ = workshop/request-list-title

1. 指定したブランチにいるか、origin のプッシュ先が指定URLと同じか確認してください。
2. pages/p00001-home.apx の見出し1行だけが変更されていることを確認し、
   そのファイルだけをステージしてください。ステージしたファイル名と差分を見せてください。
   main と作業ブランチの間に、ほかのコミットや変更がないことも確認してください。
   違うリポジトリ、ブランチ、変更内容が見つかったら止めてください。
3. 私が「このブランチをプッシュして」と返したら、コミットしてください。
   プッシュの直前に、送信先と git diff main...HEAD を照合してください。
   比較結果が見出し1行だけなら作業ブランチを origin にプッシュし、
   URLとブランチ名を教えてください。

プルリクエストは私がブラウザーで作ります。作業ブランチを送ったところで止めてください。
```

</details>

**自分で開く画面**

1. ブラウザーで演習用リポジトリの **Code** を再読み込みします。画面上部の組織名・リポジトリ名と **Private** 表示を確認し、ブランチ一覧に `workshop/request-list-title` があることを確かめます。
2. **Compare & pull request** を開きます。表示されなければ **Pull requests → New pull request** を開きます。両方のブランチが同じ演習用リポジトリにあり、**base** が `main`、**compare** が `workshop/request-list-title` であることを確認します。
3. 比較画面で `pages/p00001-home.apx` の `title` だけが「申請一覧」から「申請一覧（演習）」に変わっていれば、PRの作成に進めます。タイトルに「申請一覧の見出しを変更」と入力し、本文に新しい見出しとデモデータ4件の表示を確認した結果を書きます。内容を確認して、ご自身で **Create pull request** を押します。
4. 作成したPRの **Files changed** を開き、変更ファイルが1つで、元の `title` が赤、新しい `title` が緑で表示されることを確認します。

**実習完了**　PRの **Files changed** に、`pages/p00001-home.apx` の見出し1行の差分が表示される。同じ実行URLで新しい見出しと4件を確認できた状態で終えます。

マージやGitHub Actionsからの配備は勉強会で扱います。

---

## 取り込みの動作確認

実習前に、対象のAPEXリリースで同じZIPを使って確認します。このキットの定義はAPEX 26.1から書き出したものです。**実機での取り込み確認**　26.1・26.2ともに確認待ちです。`app/` の `mmdVersion` はそのまま使います。Oracleは古い形式の定義を新しいAPEXへ取り込んで再エクスポートする流れを案内していますが、この教材での確認は以下の手順で行います。 [Oracleの移行手順](https://docs.oracle.com/en/database/oracle/apex/26.2/apxdc/upgrading-apexlang-source-with-new-apex-release.html)

1. **環境ごとに同じZIPを新しく展開する。** 26.1と26.2の比較なら、展開先だけを分けて、どちらも `app` を開きます。片方の環境から書き出した定義は、もう片方の確認には使いません。
2. **手順2〜4で接続先を照合する。** OCIコンソールで予行用ADBを開き、APEX管理サービスでワークスペースと解析スキーマの組み合わせを確認します。手元のSQLclで `DB_UNIQUE_NAME`、DBユーザー、解析スキーマ、`VERSION_NO` を記録します。演習ワークスペースのApp Builderを開けることも確認します。
3. **初回配置する。** 手順5で、予行用スキーマにデモデータ4件を用意します。手順6の管理サービス画面で空きアプリIDと別名を確認してから、下のコマンドで取り込みます。コマンドの値は予行用に置き換えます。App BuilderでそのIDを開き、実行用ユーザーでサインインし、初期見出し「申請一覧」と北支店・西支店各2件が表示されるか確認します。
4. **見出し1行を編集して再配置する。** `app/pages/p00001-home.apx` の `requests` リージョンで `title` を「申請一覧（演習）」に変えます。同じ `app` を検査し、初回と同じコマンドで同じ予行用ID・別名に取り込みます。初回に開いた実行タブを再読み込みし、新しい見出しと同じ4件が表示されるか確認します。
5. **環境ごとに結果を記録する。** APEXの `VERSION_NO`、SQLclのバージョン、アプリID、初回と再配置の成否、画面表示の結果を控えます。失敗した場合は、SQLclのエラー全文とどの手順で止まったかを控えます。

`SQL>` で、接続と配置先を確認したうえで1行ずつ実行します。`Validation successful.` が出たら、取り込みへ進めます。

```sql
apex validate -input "appのフルパス"
apex import -input "appのフルパス" -workspace "予行ワークスペース名" -schema "予行解析スキーマ名" -id 空きアプリID -alias "予行アプリ別名"
```

初回と再配置の両方で `Import successful.` と対象IDを確認し、実行画面で見出しとデモデータが表示されれば、その環境での確認は完了です。

## 接続や権限で進めない場合

| 状況 | 先に確認すること |
| --- | --- |
| 保存済みの接続が見つからない・認証入力が必要 | 手順4の **「自分の画面でSQLclにログインする」** を開きます。 |
| 自分の画面でもADBに接続できない | 手順2の接続先と認証方式を見直します。接続できるまで、[手順1の「PCだけで見出しを変更」](#手順1作業フォルダを作って演習キットを開く) に進めます。 |
| 定義検査が失敗した | エラーに出たファイル名・行を確認し、展開した教材の `app` で検査し直します。検査結果と、対象リリースでの取り込み確認の両方を確認してから取り込みます。 |
| GitHubへのプッシュやPR作成ができない | AIエージェントに、認証エラーと送信先を表示して止めるよう伝えます。PRの代わりに手元で確認するときは、AIエージェントに `git diff --name-only main` と `git diff main -- pages/p00001-home.apx` の表示を依頼します。変更ファイルが1つで、見出しの差分が1行なら、プッシュせず手元で確認を終えられます。 |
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
