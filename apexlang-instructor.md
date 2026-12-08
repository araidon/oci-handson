# Oracle APEXlang ハンズオン 設定担当者ガイド

既存の検証用 Autonomous AI Database（ADB）にある表やビューを使い、確認用のAPEXアプリを1つ配置します。配置したアプリを実行用ユーザーで開けたら、必要に応じて参加者分を用意します。

演習では専用ADBに確認用のDBユーザーとワークスペースを作り、別のデータ所有スキーマにある共有ビューを使って、SQLcl接続からブラウザーでの実行まで確認しました。このガイドでは、既存の検証用ADBでも同じ確認ができるよう、既存スキーマを使う場合の分岐を示します。まず確認用の1組で、スキーマの割り当て、本人接続、検証成功、ブラウザーでの実行を順に確かめます。

<a name="setup-map"></a>

## 設定の全体図

![既存ADBの中で、Oracle APEXの確認用ワークスペースにアプリと実行用ユーザーを追加する。ワークスペースには既存の解析スキーマを割り当てる。アプリは解析スキーマ内の表・ビュー、または参照権限を付けた別スキーマの表・ビューを読む。SQLclは解析スキーマのDBユーザーで接続する](images/apexlang-setup/admin-setup-overview.png)

[全体図を画像で開く](images/apexlang-setup/admin-setup-overview.png)。各手順に同じ図へのリンクがあり、記号で設定箇所を確認できます。

製品アイコンの出典は [Oracle OCI Architecture Diagram Toolkit](https://docs.oracle.com/en-us/iaas/Content/General/Reference/graphicsfordiagrams.htm) です。

- **C ワークスペース**は、ADB **A** の中で動くOracle APEX **B** に作る作業場所です。ここに確認用アプリ **G** とAPEX実行用ユーザー **F** を用意します。実行用ユーザーはブラウザーでアプリにログインするときに使います。
- **D スキーマの割り当て**は、既存のDBスキーマをワークスペース **C** で使えるように関連付ける操作です。取り込み時にそのスキーマをアプリの解析スキーマとして指定すると、アプリのSQLはそのスキーマの権限で実行されます。図の例ではSQLcl **H** も同じDBユーザーで接続します。
- **① 既存の表・ビューがDにある場合**は、そのスキーマを割り当ててデータを参照します。**② 既存データが別のEにある場合**は、Dを割り当てたまま、Eの対象表・ビューへの `SELECT` をDに付与します。アプリでは `所有スキーマ.表名またはビュー名` で参照します。

### 作業前に確認する項目

下の名前やアプリIDは記入例です。実際のADBで1組分を確認し、手順中の値を置き換えてください。

| 図の位置 | 確認するもの | どこで何を確認するか |
| --- | --- | --- |
| **A** | 対象ADB | OCIコンソールで既存の検証用ADBを開きます。ワークスペースを作る先と、表・ビューがあるDBが同じであることを確認します。 |
| **B** | Oracle APEXインスタンス・リリース | ADBからAPEXを起動します。SQLclで接続したら `apex version` でリリースを確認し、対応するツールとソースを選びます。 |
| **C** | ワークスペース | APEXのAdministration Servicesで、確認用の作業場所 `APEX_LAB_01` を作るか、利用できる既存ワークスペースを選びます。 |
| **D** | DBユーザー・解析スキーマ | 利用が承認されたDBスキーマ（例 `APP_SCHEMA`）を使います。APEXのスキーマ割り当て一覧と、SQLclで接続したときに返るユーザー名を照合します。 |
| **D / E** | 既存データの参照先 | Database Actionsなどで表・ビューの所有スキーマ、名前と列を確認します。図の②なら `SALES_DATA.SALES_MONTHLY_V` のように所有スキーマ名も控えます。 |
| **F** | APEX実行用ユーザー | 対象ワークスペースの **Manage Users and Groups** に登録します。例は `LAB_RUN_01` です。 |
| **G** | 確認用アプリ | APEX管理画面でアプリID `15101` と別名 `LAB-SALES-01` の空きを確認します。取り込み後はApp Builderで配置先とIDを照合します。 |
| **H** | SQLclの接続定義 | OCIコンソールの **Database connection** またはウォレット内の `tnsnames.ora` で、使用するTNS名とホスト・ポートを確認します。 |

## 1. 当日使うPCと回線でDB接続を事前確認する

[全体図の位置](#setup-map) **H → A**。当日使うPCから既存ADBへの接続を確認します。

### 接続先ホストとポートを調べる

1. OCIコンソールで対象ADBの詳細ページを開き、**Database connection（データベース接続）** を選びます。実際にSQLclで使う認証方式（mTLSまたはTLS）を選びます。
2. **接続文字列**の一覧で、使うサービス（例 `*_low`）の行を探し、**表示**を選びます。`(ADDRESS=…)` 内の **`HOST=` と `PORT=`** を控えます。`SERVICE_NAME` はDBのサービスを示す項目なので、ポート確認にはホストとポートを使います。
3. ウォレットが手元にある場合は、ZIPのコピーを展開し、直下にある **`tnsnames.ora`** をテキストエディターで開きます。SQLclの `@` の後ろに指定するTNS名（例 `adb_service_low`）の定義を探し、その中の `HOST` と `PORT` を使います。SQLclでの接続には元のZIPを指定します。

```text
adb_service_low =
  (DESCRIPTION=
    (ADDRESS=(PROTOCOL=TCPS)(HOST=adb-host.example)(PORT=1522))
    (CONNECT_DATA=(SERVICE_NAME=service-name.example)))
```

この例で確認する宛先は `adb-host.example:1522` です。ウォレットを使うmTLS接続のポートはTCP 1522です。TLS接続では1521または1522が使われるため、その環境の接続文字列に表示された値を使います。

### 当日使うPCと回線から確認する

当日と同じPC、社内ネットワーク、VPN接続条件で実行します。以下のホストとポートは、上で確認した値に置き換えます。

**Windows PowerShell**

```powershell
$adbHost = 'adb-host.example'
$adbPort = 1522
Test-NetConnection -ComputerName $adbHost -Port $adbPort
```

Windowsのコマンドプロンプト（cmd.exe）を開いている場合は、`powershell` と入力してから上のコマンドを実行できます。

**macOS・Linuxのターミナル（sh、zsh、bash）**

```sh
adb_host='adb-host.example'
adb_port=1522
nc -vz -w 5 "$adb_host" "$adb_port"
printf '終了コード: %s\n' "$?"
```

**この工程の完了形**　PowerShellでは `TcpTestSucceeded : True`、シェルでは `nc` の終了コード `0` が出ます。通信できない場合は、ネットワーク管理者に接続元と宛先のホスト・ポートを伝えます。TCP到達を確認したら、手順5のSQLclログインと、同じPCからのAPEXブラウザーアクセスも確認します。

![使用するTNS定義のホストとポートを控え、当日のPCからTCP到達を確認する。WindowsはTcpTestSucceededがTrue、macOSとLinuxはncの終了コードが0](images/apexlang-setup/admin-network-ready.png)

[Oracle公式｜ADBの接続方式とポート](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/connect-introduction.html) · [接続文字列の表示とウォレットの取得](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/connect-download-wallet.html) · [Microsoft Learn｜Test-NetConnection](https://learn.microsoft.com/ja-jp/powershell/module/nettcpip/test-netconnection)

## 2. APEXワークスペースと解析スキーマを用意する

[全体図の位置](#setup-map) **A → B → C、C → D**。既存ADBのAPEXにワークスペースを用意し、既存の解析スキーマを割り当てます。

1. OCIコンソールで対象ADBを開き、APEXのリンクから **Administration Services** にAPEXインスタンス管理者としてサインインします。
2. 新しく作る場合は **Create Workspace** を開きます。利用が承認された既存の解析スキーマがある場合は **Existing Schema** を選び、**Database User** に例の `APP_SCHEMA`、**Workspace Name** に `APEX_LAB_01` を指定します。解析スキーマも新設する場合は **New Schema** で確認用のDBユーザーを作成します。ADBの `ADMIN` はワークスペースに割り当てられません。
3. 新規作成・既存利用のどちらでも **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** を開きます。**Workspace が `APEX_LAB_01`、Schema が `APP_SCHEMA`** の行を確認します。別のスキーマの行だけがある場合は、既存の行を残し、**Add Schema → Existing** でSQLclから接続するスキーマを追加します。追加後に一覧を開き直し、対象の組み合わせを確認します。
4. DB管理者は、接続に使うDBユーザーが利用可能で `CREATE SESSION` を持つことを確認します。接続時に `ORA-01045` が出た場合は、同じADBの **Database Actions → SQL** などから権限を確認し、不足している場合に次の権限を対象DBユーザーに付与します。

```sql
GRANT CREATE SESSION TO APP_SCHEMA;
```

解析スキーマはアプリのSQLを実行するDBスキーマです。この演習ではSQLclの接続ユーザー、ワークスペースに割り当てたスキーマ、取り込み時の `-schema` を揃えます。

演習の初期設定では `ORA-01045` が出て、`CREATE SESSION` の付与後にSQLclで接続できました。その後、ワークスペースは作成済みでも接続ユーザーと同じスキーマの割り当てがなく、APEXlangの検証が失敗しました。既存の割り当てを残して接続ユーザーのスキーマを追加すると、同じソースで検証できました。

**この工程の完了形**　ワークスペースと解析スキーマの割り当てが管理画面で確認できます。使う表・ビューの所有者が別スキーマなら、手順4で参照権限を設定します。

![既存ADB内のAPEXワークスペースAPEX_LAB_01に、既存のAPP_SCHEMAを割り当てる](images/apexlang-setup/admin-workspace-schema.png)

[Oracle公式｜ADBでワークスペースを作成する](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/apex-create-workspace.html) · [ワークスペースとスキーマの割り当て](https://docs.oracle.com/en/database/oracle/apex/26.2/aeadm/managing-workspace-to-schema-assignments.html)

## 3. APEXの実行用ユーザーを登録する

[全体図の位置](#setup-map) **C → F**。対象ワークスペースに、アプリのログインに使うユーザーを登録します。

実行用ユーザーは、ブラウザーで配置済みのアプリにログインするためのAPEXユーザーです。ワークスペースを設定する管理者、SQLclで接続するDBユーザーと役割が異なります。App Builderでアプリを編集する人には、運用に合わせて開発者権限を付けます。

1. 対象ワークスペースにワークスペース管理者としてサインインし、**Administration → Manage Users and Groups → Create User** を開きます。
2. ユーザー名、必要なメールアドレス、パスワードを設定します。ブラウザーでアプリだけを使うユーザーは、ワークスペース管理者と開発者の設定を両方オフにします。アカウントの状態を **Unlocked** にして登録します。初回のパスワード変更は環境の運用方針に従います。変更が必須なら、本人が初回ログインとパスワード変更を済ませるところまで確認します。
3. 作成後にユーザー一覧で `LAB_RUN_01` を開き、対象ワークスペースへの登録と、管理者・開発者の設定がオフであることを確認します。ユーザー種別が表示される画面では **End User** が目印です。

この演習アプリの認証には **Oracle APEX Accounts** を使います。既存アプリの認証方式は対象の構成を確認してください。

**この工程の完了形**　対象ワークスペースに `LAB_RUN_01` があり、アプリの実行に必要なアカウントが用意できています。実際のログインは配置後に手順7で確認します。

![APEXインスタンス管理者、ワークスペース管理者、SQLclのDBユーザー、アプリ実行用のAPEXユーザーの役割とサインイン先](images/apexlang-setup/admin-account-roles.png)

[Oracle公式｜ワークスペースのユーザー管理](https://docs.oracle.com/en/database/oracle/apex/26.2/aeadm/managing-users-in-a-workspace.html) · [Oracle APEX Accounts](https://docs.oracle.com/en/database/oracle/apex/26.2/htmdb/apex-accounts.html)

## 4. 解析スキーマに販売ビューの参照権限を付与する

[全体図の位置](#setup-map) **Dの① / D → Eの②**。アプリから読みたい既存データの場所を確認します。別スキーマのデータを読む場合は参照権限を設定します。

まず既存の表・ビューから、アプリが読む対象とデータの所有スキーマを決めます。Data DictionaryやDatabase ActionsのSQLワークシートで、対象の名前と列を確認します。下は `SALES_DATA.SALES_MONTHLY_V` を使う例です。表を直接使う場合は、その表の名前と実際の列名を指定します。

| データの所在 | 必要な作業 |
| --- | --- |
| `APP_SCHEMA` が表・ビューの所有者 | その表・ビューを参照します。自身のオブジェクトへの追加の `GRANT` は不要です。 |
| 表・ビューが別スキーマにある | データ所有者が対象オブジェクトの `SELECT` を `APP_SCHEMA` に直接付与します。アプリではスキーマ名を付けて参照します。 |

別スキーマのビューを使う場合は、データ所有者で接続して次を実行します。

```sql
GRANT SELECT ON SALES_DATA.SALES_MONTHLY_V TO APP_SCHEMA;
```

**この工程の完了形**　解析スキーマで接続し、既存の表・ビューを参照できます。手順5で読み取りを確認します。アプリ作成時に対象月・店名・地域・部数などの表示項目と列名の対応を指定します。

![アプリの解析スキーマAPP_SCHEMAが別の所有スキーマにある既存ビューをスキーマ名付きで参照する](images/apexlang-setup/admin-existing-data.png)

<details>
<summary>既存データが使えない場合に公開サンプルを用意する</summary>

データ所有スキーマに同名オブジェクトがなく、ビューを作成できることを確認します。SQLclではデータ所有者で接続し、[販売データ作成SQL](apexlang-sales.sql)を保存したフォルダで `@apexlang-sales.sql` を実行します。Database ActionsではSQLワークシートにファイルの内容を貼り、スクリプトとして実行します。別スキーマの解析ユーザーで使う場合は、作成した `LAB_SALES_V` への `SELECT` を直接付与します。

サンプルの期間は2024年1月から2025年12月までです。6店舗・24か月分の144行を返します。列は `SALES_MONTH`（月初の `DATE`）、`STORE_NAME`、`REGION`、`SALES_COPIES` です。対象月の初期値にはビューの最新月を使います。

</details>

<details>
<summary>自由演習の地図と規程検索も用意する</summary>

- 地図の演習では[演習用の地図データ](apexlang-map-points.json)を案内します。
- 規程検索を試す場合は、データ所有者として[共通規程データ作成SQL](apexlang-docs.sql)を実行します。読み取り専用ビュー `LAB_DOC_COMMON_V` への `SELECT` を解析スキーマに直接付与します。参加者と同じ権限で「休止日」を検索し、月次点検規程の第2節と抜粋が出ることを確認します。

</details>

## 5. SQLclで対象ADBとビューを確認する

[全体図の位置](#setup-map) **H → D → 既存データ**。解析スキーマのDBユーザーで接続して、表やビューを読み取ります。

[参加者ガイド](apexlang.md)で、対象APEXリリースに対応するSQLclとJavaを確認します。ターミナルでSQLclを起動し、`SQL>` が出たらウォレットを指定します。

```text
sql -noupdates /nolog
```

```sql
set cloudconfig /path/to/instance-wallet.zip
connect APP_SCHEMA@adb_service_low
```

ZIPのパスと `adb_service_low` を実際の値に置き換えます。WindowsのZIPパスは `C:/apex-lab/instance-wallet.zip` のように指定できます。`Password?` が表示されたらDBユーザーのパスワードを端末に入力します。接続後、以下を1行ずつ実行します。

```sql
SELECT USER AS DB_USER FROM DUAL;
apex version
SELECT *
FROM SALES_DATA.SALES_MONTHLY_V
FETCH FIRST 1 ROW ONLY;
```

**この工程の完了形**　DBユーザーに `APP_SCHEMA` が表示され、APEXリリースが対象環境と一致します。手順4で選んだ既存の表・ビューから行が返ることを確認します。以下は保存した接続で再接続した場合の表示例です。

接続先に確信が持てない場合は、OCIで選んだ対象ADBの **Database Actions → SQL** と、MacまたはWindowsのSQLclの両方で次を実行し、DBとコンテナの識別値を照合します。SQLcl側では `DB_USER` が割り当てと一致することも確認します。

```sql
SELECT USER AS DB_USER,
       SYS_CONTEXT('USERENV', 'DB_UNIQUE_NAME') AS DB_UNIQUE_NAME,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS CON_NAME
FROM DUAL;
```

保存済み接続は、当該PCとログインユーザーの環境で登録済みの場合に使えます。別のPCで登録した名前を指定して `Unknown connection` が出た場合は、この節のウォレットとTNS名を指定する手順で接続します。保存が必要ならそのPCで設定し、新しいSQLclプロセスから接続とユーザー名を確認します。

![SQLclでSELECT USERを実行し、割り当てたDBユーザー名が表示された例](images/apexlang-setup/wallet-connected.png)

[Oracle公式｜SQLclからウォレットで接続する](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/connect-tools.html) · [SQLclの接続と保存済み接続](https://docs.oracle.com/en/database/oracle/sql-developer-command-line/26.3/sqcug/connecting-database.html)

## 6. 確認用アプリを検証して配置する

[全体図の位置](#setup-map) **HからCのGに配置**。SQLclで定義を検証し、確認用ワークスペースに取り込みます。

1. 初回配置に使うアプリIDがAPEXインスタンス全体で未使用か、別名が対象ワークスペース内で未使用かを確認します。管理画面の **Administration Services → Manage Workspaces → Manage Applications → Application Attributes** で既存アプリを照合します。
2. 確認用のAPEXlangソースを用意します。ソースがなければ、[参加者ガイド](apexlang.md)の「一覧を作って配置する」の指示に、手順4・5で確認した表・ビューのスキーマ付き名称と実際の列を添えます。認証に **Oracle APEX Accounts** を指定し、一覧ページをログイン必須にします。指示文の配置部分は「検証・配置はせず、生成したフォルダを教えて」に置き換えます。
3. ソースのルートに `application.apx` と `.apex/apexlang.json` があることを確認します。演習用のソースは、接続先で確認したAPEXのリリースに合わせて生成しました。 `mmdVersion` は手で変更せず、配置先に合わせて生成したソース、または対応リリースのエクスポートを使います。以下の `./app` はソースのルートへのパスです。

```sql
apex validate -input ./app -workspace APEX_LAB_01
```

`Validation successful.` または「検証成功」の表示を確認します。演習では、ワークスペース無効で検証が失敗した際も終了コード `0` が返りました。成功の表示がない場合や未解決のエラー・警告がある場合は、取り込みに進む前に原因を確認して再検証します。検証成功を確認したら同じSQLcl接続で取り込みます。IDと別名は空き確認済みの値に置き換えます。

```sql
apex import -input ./app -workspace APEX_LAB_01 -schema APP_SCHEMA -id 15101 -alias LAB-SALES-01
```

**この工程の完了形**　出力に `Import successful.` と対象ワークスペース・アプリIDが表示され、App Builderのアプリ一覧にも同じIDが表示されます。

![ソースを検証し、対象ワークスペースにアプリを取り込んで、ブラウザーで開く流れ](images/apexlang-setup/first-import.png)

[Oracle公式｜SQLclでAPEXlangを検証・配置する](https://docs.oracle.com/en/database/oracle/apex/26.2/apxdc/using-sqlcl-apexlang.html)

## 7. ブラウザーでログインと表示を確認する

[全体図の位置](#setup-map) **ブラウザー → G、認証にFを使用**。アプリを開き、実行用ユーザーでログインすると一覧が表示されることを確認します。

1. App Builderで確認用アプリを開き、**Shared Components → Authentication Schemes** で **Oracle APEX Accounts** が現在の認証方式になっていることを確認します。Page Designerで一覧ページの認証設定が **Page Requires Authentication** であることも確認します。
2. **Run Application** で実行URLを控えます。セッションIDを外したURLをプライベートウィンドウで開き、手順3の実行用ユーザーでログインします。
3. 販売一覧が表示され、対象月を変更すると一覧が切り替わることを確認します。再配置も試す場合は、見た目を一つ変え、同じワークスペース・スキーマ・アプリID・別名で取り込み直します。同じURLを開いて変更を確かめます。

参加者ごとに専用の実行用ユーザーを登録する構成では、別のワークスペースにだけ登録した演習ユーザーで、対象アプリにログインできないことも確認します。

**この工程の完了形**　APEXの実行用ユーザーでログインでき、対象月の選択に応じて販売一覧が切り替わります。再配置した場合は、同じURLで変更した画面を確認できます。

![同じアプリの実行URLで販売一覧を開き、配置後に画面の変更が反映された表示例](images/apexlang-setup/app-before-after.png)

| 止まった箇所 | 最初に確認すること |
| --- | --- |
| SQLclがADBに到達しない | 当日のPC・回線から接続定義のホストとポートへのTCP到達性を確認します。TCPが通る場合はTNS名、ウォレット、ADBのアクセス設定も照合します。 |
| `Unknown connection` | そのPCの保存済み接続を確認します。未登録ならウォレットとTNS名を指定して接続します。 |
| `ORA-01045` | 接続するDBユーザーの `CREATE SESSION` |
| `ORA-00942` | 対象ADBに表・ビューが存在するか、所有スキーマ付きの名称が合っているかを確認します。別スキーマなら解析スキーマへの直接の `SELECT` も照合します。 |
| DB接続はできるがワークスペースが無効 | SQLclと管理画面のADBが一致するかを確認し、SQLclの接続ユーザーと同じスキーマが対象ワークスペースに割り当てられているかを一覧で確認します。 |
| 取り込みが失敗 | 検証の成功表示、APEXリリース、取り込み先のワークスペースと解析スキーマ、アプリID・別名の空きを照合します。 |
| ブラウザーのログインが失敗 | 実行URL、アプリの認証方式、実行用ユーザーの登録先と状態 |

## 8. 参加者に案内する

[全体図の位置](#setup-map) **C・D・F・G・H**。確認用の1組で動作したら、参加者に割り当てと接続先を伝えます。

- [参加者ガイド](apexlang.md)と、割り当てたワークスペース・解析スキーマ・アプリID・別名を案内します。
- ウォレットZIPと各自のログイン情報は、用途を添えて指定の経路で本人に渡します。実際の接続情報やパスワードはGitHubに載せません。
- 開催前に参加者のPCと回線からSQLclで接続し、本人のDBユーザー名が返ることを確認します。

**この工程の完了形**　参加者が自分の割り当てを確認でき、当日のPCから本人のDBユーザーでログインできます。

![設定担当者が接続先と割り当てを渡し、参加者が当日のPCでSQLclにログインして自分のDBユーザー名を確認する](images/apexlang-setup/admin-handoff.png)

### 設定担当者が記入する接続プロンプト

`〈 〉` を埋めてから本人に渡します。販売ビューにはスキーマ付きの名前と、対象月・店名・地域・販売部数に対応する列名を入れます。接続名は下の指示でAIエージェントが決めます。

下のプロンプトは、参加者のPCに接続とパスワードの保存が許可されている場合に使います。保存しない場合は、手順5のコマンドで接続し、そのSQLclセッションで検証と配置を行います。

```text
TNS名 = 〈ウォレットの接続先〉
DBユーザー・解析スキーマ = 〈DBユーザー名・スキーマ名〉
APEXリリース = 〈リリース〉
ワークスペース = 〈ワークスペース名〉
アプリID・別名 = 〈空き確認済みのID・別名〉
販売ビューと列 = 〈スキーマ付きビュー名と対応する列〉

最初に、今開いているローカルの作業フォルダを表示し、演習に使うフォルダか私に確認して。違う場合は既存の演習フォルダを開くよう案内し、確認できたらウォレットZIPの保存場所を聞いて。手元の対話端末でSQLclを /nolog で起動し、接続名を apexlab- に上のアプリIDを続けた名前にして、CONNECT の -save、-savepwd、-cloudconfig で保存して。DBパスワードは私が端末に入力するので、チャットでは聞かないで。対話端末を開けなければ、私が実行するコマンドを表示して。

同名の接続は設定が一致する場合だけ再利用し、上書きはしないで。新しいSQLclから保存した接続名で再接続して、SELECT USER FROM DUAL; と apex version で割り当てと一致するか確認して。不一致や接続エラーがあれば止めて。確認できたら切断し、この接続と割り当てを次の指示で使って。アプリはまだ作らないで。
```
