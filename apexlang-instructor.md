# Oracle APEXlang ハンズオン 設定担当者ガイド

既存の検証用 Autonomous AI Database（ADB）にある表やビューを使い、確認用のAPEXアプリを1つ配置します。配置したアプリを実行用ユーザーで開けたら、必要に応じて参加者分を用意します。

演習では専用ADBに確認用のDBユーザーとワークスペースを作り、別に用意したデータ所有スキーマの共有ビューを参照しました。SQLcl接続からブラウザーでの実行までを確認しています。既存の検証用ADBで作業するときは、まず1組分のスキーマ割り当て、本人接続、検証成功、ブラウザーでの実行を順に確かめます。

<a name="setup-map"></a>

## 設定の全体図

![SQLclからADBへのDB接続を実線で、同じ接続で実行するapex importによるワークスペースへのアプリ配置を破線で示す。配置済みのアプリは解析スキーマの権限で、別のデータ所有スキーマ内のビューを参照する](images/apexlang-setup/admin-setup-overview.png)

[全体図を画像で開く](images/apexlang-setup/admin-setup-overview.png)。各手順の冒頭に、図のどこを設定するかを示しています。

製品アイコンの出典は [Oracle OCI Architecture Diagram Toolkit](https://docs.oracle.com/en-us/iaas/Content/General/Reference/graphicsfordiagrams.htm) です。

- **確認用ワークスペース**は、ADBの中で動くOracle APEXに作る作業場所です。ここに確認用アプリと、ブラウザーでのアプリログインに使うAPEX実行用ユーザーを用意します。
- **実線はSQLclのDB接続、破線はアプリの配置です。** 解析スキーマのDBユーザーでADBに接続します。同じSQLclセッションで `apex import` を実行すると、`-workspace` で指定したワークスペースにアプリが登録されます。
- **スキーマの割り当て**は、ワークスペースで使うDBスキーマを関連付ける操作です。取り込み時に `-schema` で解析スキーマを指定すると、実行時のアプリのSQLはそのスキーマの権限で動きます。
- **データ所有スキーマ**は表・ビューを置く場所です。演習の構成では、確認用ワークスペースに解析スキーマを割り当て、別のデータ所有スキーマから必要なビューの `SELECT` を付与しました。アプリがそのビューを読むための権限は、この `SELECT` で設定します。既存ADBで表・ビューが解析スキーマ内にある場合は、その表・ビューを使います。

### 作業前に確認する項目

下の名前やアプリIDは記入例です。実際のADBで1組分を確認し、手順中の値を置き換えてください。このガイドのSQLcl接続例は、ウォレットを使うmTLS構成です。

| 図に出てくるもの | どこで何を確認するか |
| --- | --- |
| 対象ADB | OCIコンソールで既存の検証用ADBを開きます。ワークスペースを作る先と、表・ビューがあるDBが同じであることを確認します。 |
| Oracle APEXインスタンス | ADBからAPEXを起動します。SQLclで接続したら `apex version` でリリースを確認し、対応するツールとソースを選びます。 |
| 確認用ワークスペース | APEXのAdministration Servicesで、確認用の作業場所 `APEX_LAB_01` を作るか、利用できる既存ワークスペースを選びます。 |
| アプリの解析スキーマ | 利用が承認されたDBスキーマ（例 `APP_SCHEMA`）を使います。APEXのスキーマ割り当て一覧と、SQLclで接続したときに返るユーザー名を照合します。 |
| 表・ビューの所有スキーマ | Database Actionsなどで既存の表・ビューの所有者、名前、列を確認します。別スキーマなら `SALES_DATA.SALES_MONTHLY_V` のように所有者付きの名前を控えます。 |
| APEX実行用ユーザー | APEXの **管理サービス** から登録先のワークスペースを選びます。例は `LAB_RUN_01` です。 |
| 確認用アプリ | APEX管理画面でアプリID `15101` と別名 `LAB-SALES-01` の空きを確認します。取り込み後はApp Builderで配置先とIDを照合します。 |
| SQLclの接続定義 | OCIコンソールの **Database connection** またはウォレット内の `tnsnames.ora` で、使用するTNS名とホスト・ポートを確認します。 |

## 1. 当日使うPCと回線でDB接続を事前確認する

**この工程の完了形**　PowerShellでは `TcpTestSucceeded : True`、シェルでは `nc` の終了コード `0` が出ます。

![使用するTNS定義のホストとポートを控え、当日のPCからTCP到達を確認する。WindowsはTcpTestSucceededがTrue、macOSとLinuxはncの終了コードが0](images/apexlang-setup/admin-network-ready.png)

[全体図の位置](#setup-map) **SQLclからADBへのDB接続**。当日使うPCから接続先に到達できるか確認します。

### 接続先ホストとポートを調べる

1. OCIコンソールで対象ADBの詳細ページを開き、**Database connection（データベース接続）** を選びます。このガイドの接続例では **相互TLS** の接続文字列を使います。TLSで接続する環境では **TLS** を選びます。

   ![ADB詳細ページの「データベース接続」ボタン](images/apexlang-setup/console-adb-connection-button.jpg)

2. **接続文字列**の一覧で、使用するTNS名（例 `*_low`）の行を探します。同じ行の **接続文字列** 列で、`(ADDRESS=…)` 内の **`HOST=` と `PORT=`** を控えます。列に **表示** ボタンがある場合は、押すと全文を確認できます。

   ![接続文字列の一覧。相互TLSの例で、対象行の port=1522 と host= の位置を枠で示す。TNS名、ホスト名、サービス名は伏せ字](images/apexlang-setup/console-adb-connection-host-port.jpg)

   画像の枠は `*_low` の行です。ポート確認に使うのは `HOST` と `PORT` です。`SERVICE_NAME` はDBの接続サービスを識別する値です。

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

通信できない場合は、ネットワーク管理者に接続元と宛先のホスト・ポートを伝えます。TCP到達を確認したら、手順5のSQLclログインと、同じPCからのAPEXブラウザーアクセスも確認します。

[Oracle公式｜ADBの接続方式とポート](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/connect-introduction.html) · [接続文字列の表示とウォレットの取得](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/connect-download-wallet.html) · [Microsoft Learn｜Test-NetConnection](https://learn.microsoft.com/ja-jp/powershell/module/nettcpip/test-netconnection)

## 2. APEXワークスペースと解析スキーマを用意する

**この工程の完了形**　ワークスペースと解析スキーマの割り当てが管理画面で確認できます。使う表・ビューの所有者が別スキーマなら、手順4で参照権限を設定します。

![既存ADB内のAPEXワークスペースAPEX_LAB_01に、既存のAPP_SCHEMAを割り当てる](images/apexlang-setup/admin-workspace-schema.png)

[全体図の位置](#setup-map) **APEX管理画面からワークスペースを作り、解析スキーマを割り当てる**。

1. OCIコンソールで対象ADBの詳細ページを開き、**Apexインスタンス名** のリンクから **APEXの起動** を選びます。

   ![OCIコンソールのAPEXインスタンス詳細にある「APEXの起動」ボタン](images/apexlang-setup/console-apex-launch.jpg)

   APEXのサインイン画面で **Administration Services（管理サービス）** を開きます。

   ![APEXサインイン画面の「管理サービス」リンク](images/apexlang-setup/console-apex-admin-link.jpg)

   管理サービスが開いたら、ADBの `ADMIN` パスワードでサインインします。

   ![管理サービスのサインイン案内](images/apexlang-setup/console-apex-admin-sign-in.jpg)

2. 既存ワークスペースを使う場合は、そのワークスペースの管理者でApp Builderに入れることを確認し、次のスキーマ割り当ての確認に進みます。新しく作る場合は **Create Workspace** を開きます。利用が承認された既存の解析スキーマがある場合は **Existing Schema（既存のスキーマ）** を選びます。解析スキーマも新設する場合は **New Schema（新規のスキーマ）** で確認用のDBユーザーを作成します。

   ![ワークスペース作成の「新規のスキーマ」と「既存のスキーマ」の選択画面](images/apexlang-setup/console-workspace-schema-choice.jpg)

   既存のスキーマを選んだ場合は、**Database User** に解析スキーマ（例 `APP_SCHEMA`）、**Workspace Name** にワークスペース名（例 `APEX_LAB_01`）を指定します。ADBの `ADMIN` はワークスペースに割り当てられません。

   ![既存スキーマを使う作成フォーム。データベース・ユーザー、ワークスペース名、ワークスペース・ユーザー名、パスワードの入力欄](images/apexlang-setup/console-workspace-existing-schema.jpg)

   このフォームでは **ワークスペース・ユーザー名** と **ワークスペース・パスワード** に、ワークスペースにサインインする管理者の資格情報を指定し、**ワークスペースの作成** を押します。

3. 新規作成・既存利用のどちらでも **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** を開きます。**Workspace が `APEX_LAB_01`、Schema が `APP_SCHEMA`** の行を確認します。別のスキーマの行だけがある場合は、既存の行を残し、**Add Schema → Existing** でSQLclから接続するスキーマを追加します。追加後に一覧を開き直し、対象の組み合わせを確認します。
4. DB管理者は、接続に使うDBユーザーが利用可能で `CREATE SESSION` を持つことを確認します。接続時に `ORA-01045` が出た場合は、同じADBの **Database Actions → SQL** などから権限を確認し、不足している場合に次の権限を対象DBユーザーに付与します。

```sql
GRANT CREATE SESSION TO APP_SCHEMA;
```

解析スキーマはアプリのSQLを実行するDBスキーマです。この演習ではSQLclの接続ユーザー、ワークスペースに割り当てたスキーマ、取り込み時の `-schema` を揃えます。

演習の初期設定では `ORA-01045` が出て、`CREATE SESSION` の付与後にSQLclで接続できました。その後、ワークスペースは作成済みでも接続ユーザーと同じスキーマの割り当てがなく、APEXlangの検証が失敗しました。既存の割り当てを残して接続ユーザーのスキーマを追加すると、同じソースで検証できました。

[Oracle公式｜ADBでワークスペースを作成する](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/apex-create-workspace.html) · [ワークスペースとスキーマの割り当て](https://docs.oracle.com/en/database/oracle/apex/26.2/aeadm/managing-workspace-to-schema-assignments.html)

## 3. APEXの実行用ユーザーを登録する

**この工程の完了形**　対象ワークスペースのユーザー一覧に実行用ユーザーがあり、**管理者ユーザー** と **開発者ユーザー** が両方 **いいえ** です。図は `APEX_LAB_01` に `LAB_RUN_01` を登録した場合の例です。

![対象ワークスペース APEX_LAB_01 に登録された実行用ユーザー LAB_RUN_01。管理者ユーザーと開発者ユーザーは両方「いいえ」で、ユーザー種別は End User](images/apexlang-setup/admin-runtime-user-ready.png)

[全体図の位置](#setup-map) **確認用ワークスペースのAPEX実行用ユーザー**。アプリのログインに使うユーザーを登録します。

実行用ユーザーは、ブラウザーで配置済みのアプリにログインするためのAPEXユーザーです。ワークスペースを設定する管理者、SQLclで接続するDBユーザーと役割が異なります。App Builderでアプリを編集する人には、運用に合わせて開発者権限を付けます。

1. インスタンスの **管理サービス → ワークスペース・タスク → ユーザーの作成** を開きます。以下の画面例もこの経路のものです。ワークスペース管理者は、対象ワークスペースの **Administration → Manage Users and Groups → Create User** からも登録できます。

2. **ユーザー属性** でユーザー名と必要な電子メール・アドレスを入力します。

   ![「ユーザー属性」のユーザー名と電子メール・アドレスの入力欄](images/apexlang-setup/console-user-attributes.jpg)

   管理サービスのフォームでは、**アカウント権限** の **ワークスペース** で登録先を指定します。アプリの実行用ユーザーは **管理者ユーザー** を **いいえ** にしてから、**開発者ユーザー** も **いいえ** にします。**アカウントの可用性** は **Unlocked（ロック解除済）** にします。画像はフォームを開いたときの初期表示です。

   ![「アカウント権限」のワークスペース、管理者ユーザー、開発者ユーザーの設定欄](images/apexlang-setup/console-user-privileges.jpg)

   **パスワード** と確認欄を入力します。初回のパスワード変更は環境の運用方針に従います。

   ![パスワード、確認入力、初回使用時の変更に関する設定欄](images/apexlang-setup/console-user-password.jpg)

   **ユーザーの作成** で登録します。初回のパスワード変更が必須なら、本人が初回ログインとパスワード変更を済ませるところまで確認します。

3. 作成後に対象ワークスペースのユーザー一覧で `LAB_RUN_01` を開きます。**アカウント権限** で冒頭の図と照合します。ユーザー種別が表示される画面では **End User** が目印です。実際のログインはアプリを配置したあと、工程7で確認します。

この演習アプリの認証には **Oracle APEX Accounts** を使います。既存アプリの認証方式は対象の構成を確認してください。

[Oracle公式｜管理サービスでのユーザー管理](https://docs.oracle.com/en/database/oracle/apex/26.2/aeadm/managing-users-across-an-oracle-apex-instance.html) · [ワークスペースのユーザー管理](https://docs.oracle.com/en/database/oracle/apex/26.2/aeadm/managing-users-in-a-workspace.html) · [Oracle APEX Accounts](https://docs.oracle.com/en/database/oracle/apex/26.2/htmdb/apex-accounts.html)

## 4. 解析スキーマに販売ビューの参照権限を付与する

**この工程の完了形**　解析スキーマから、一覧に使う表・ビューを参照できます。工程5で行が返ることを確認します。図は、データ所有スキーマが別にある場合の例です。

![アプリの解析スキーマAPP_SCHEMAが別の所有スキーマにある既存ビューをスキーマ名付きで参照する](images/apexlang-setup/admin-existing-data.png)

[全体図の位置](#setup-map) **解析スキーマから表・ビューへの参照**。既存データが別スキーマにある場合は参照権限を設定します。

まず既存の表・ビューから、アプリが読む対象とデータの所有スキーマを決めます。Data DictionaryやDatabase ActionsのSQLワークシートで、対象の名前と列を確認します。一覧に使う対象月・店名・地域・部数が、それぞれどの列に入っているかを控えます。下は `SALES_DATA.SALES_MONTHLY_V` を使う例です。

| データの所在 | 必要な作業 |
| --- | --- |
| `APP_SCHEMA` が表・ビューの所有者 | その表・ビューを参照します。自身のオブジェクトへの追加の `GRANT` は不要です。 |
| 表・ビューが別スキーマにある | データ所有者が対象オブジェクトの `SELECT` を `APP_SCHEMA` に直接付与します。アプリではスキーマ名を付けて参照します。 |

別スキーマのビューを使う場合は、データ所有者で接続して次を実行します。演習の構成ではこの権限付与で参照でき、データ所有スキーマをワークスペースに追加する作業は不要でした。

```sql
GRANT SELECT ON SALES_DATA.SALES_MONTHLY_V TO APP_SCHEMA;
```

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

**この工程の完了形**　DBユーザーに `APP_SCHEMA` が表示され、APEXリリースが対象環境と一致します。手順4で選んだ既存の表・ビューから行が返ることを確認します。

![SQLclで確認する3項目。DB_USERはAPP_SCHEMA、APEXリリースは対象環境と一致し、工程4で選んだ表やビューから行が返る](images/apexlang-setup/admin-sqlcl-checks-ready.png)

[全体図の位置](#setup-map) **SQLclから解析スキーマに接続し、表・ビューを参照**。

[参加者ガイド](apexlang.md)で、対象APEXリリースに対応するSQLclとJavaを確認します。mTLS接続用のウォレットが手元にない場合は、対象ADBの **データベース接続** で **ウォレットのダウンロード** を選びます。

![データベース接続パネルの「ウォレットのダウンロード」](images/apexlang-setup/console-adb-connection-panel.jpg)

ターミナルでSQLclを起動し、`SQL>` が出たらウォレットを指定します。

```text
sql -noupdates /nolog
```

```sql
set cloudconfig /path/to/instance-wallet.zip
connect APP_SCHEMA@adb_service_low
```

ZIPのパス、`APP_SCHEMA`、`adb_service_low` を実際の値に置き換えます。WindowsのZIPパスは `C:/apex-lab/instance-wallet.zip` のように指定できます。`Password?` が表示されたらDBユーザーのパスワードを端末に入力します。接続後、以下を上から順に実行します。最後の `SELECT` は、工程4で選んだ表・ビューの名前に置き換えて実行します。公開サンプルを用意した場合は、その所有スキーマの `LAB_SALES_V` を使います。

```sql
SELECT USER AS DB_USER FROM DUAL;
apex version
SELECT *
FROM SALES_DATA.SALES_MONTHLY_V
FETCH FIRST 1 ROW ONLY;
```

接続先に確信が持てない場合は、OCIで選んだ対象ADBの **Database Actions → SQL** と、MacまたはWindowsのSQLclの両方で次を実行し、DBとコンテナの識別値を照合します。SQLcl側では `DB_USER` が割り当てと一致することも確認します。

```sql
SELECT USER AS DB_USER,
       SYS_CONTEXT('USERENV', 'DB_UNIQUE_NAME') AS DB_UNIQUE_NAME,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS CON_NAME
FROM DUAL;
```

保存済み接続は、当該PCとログインユーザーの環境で登録済みの場合に使えます。別のPCで登録した名前を指定して `Unknown connection` が出た場合は、この節のウォレットとTNS名を指定する手順で接続します。保存が必要ならそのPCで設定し、新しいSQLclプロセスから接続とユーザー名を確認します。

[Oracle公式｜SQLclからウォレットで接続する](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/connect-tools.html) · [SQLclの接続と保存済み接続](https://docs.oracle.com/en/database/oracle/sql-developer-command-line/26.3/sqcug/connecting-database.html)

## 6. 確認用アプリを検証して配置する

**この工程の完了形**　出力に `Import successful.` と対象ワークスペース・アプリIDが表示され、App Builderのアプリ一覧にも同じIDが表示されます。

![取り込み後の照合例。SQLclの取り込み成功と、APEX_LAB_01のApp Builderに表示されるアプリID 15101を確認](images/apexlang-setup/admin-import-ready.png)

[全体図の位置](#setup-map) **SQLclで検証し、確認用ワークスペースにアプリを配置**。DBに接続済みのSQLclから `apex import` を実行します。

1. 初回配置に使うアプリIDがAPEXインスタンス全体で未使用か、別名が対象ワークスペース内で未使用かを確認します。管理画面の **Administration Services → Manage Workspaces → Manage Applications → Application Attributes** で既存アプリを照合します。
2. 確認用のAPEXlangソースを用意します。ソースがなければ、[参加者ガイド](apexlang.md)の「一覧を作って配置する」の指示に、手順4・5で確認した表・ビューのスキーマ付き名称と実際の列を添えます。認証に **Oracle APEX Accounts** を指定し、一覧ページをログイン必須にします。指示文の配置部分は「検証・配置はせず、生成したフォルダを教えて」に置き換えます。
3. ソースのルートに `application.apx` と `.apex/apexlang.json` があることを確認します。演習用のソースは、接続先で確認したAPEXのリリースに合わせて生成しました。`mmdVersion` は手で変更せず、配置先に合わせて生成したソース、または対応リリースのエクスポートを使います。以下の `./app` はソースのルートへのパスです。ワークスペース名とスキーマ名も実際の値に置き換えます。

```sql
apex validate -input ./app -workspace APEX_LAB_01
```

`Validation successful.` または「検証成功」の表示を確認します。演習では、ワークスペース無効で検証が失敗した際も終了コード `0` が返りました。成功の表示がない場合や未解決のエラー・警告がある場合は、取り込みに進む前に原因を確認して再検証します。検証成功を確認したら同じSQLcl接続で取り込みます。IDと別名は空き確認済みの値に置き換えます。

```sql
apex import -input ./app -workspace APEX_LAB_01 -schema APP_SCHEMA -id 15101 -alias LAB-SALES-01
```

`Import successful.` の表示と対象ワークスペース・アプリIDを確認し、App Builderの対象ワークスペースで同じIDのアプリを開きます。

[Oracle公式｜SQLclでAPEXlangを検証・配置する](https://docs.oracle.com/en/database/oracle/apex/26.2/apxdc/using-sqlcl-apexlang.html)

## 7. ブラウザーでログインと表示を確認する

**この工程の完了形**　APEXの実行用ユーザーでログインでき、対象月の選択に応じて販売一覧が切り替わります。再配置した場合は、同じURLで変更した画面を確認できます。

![実行用ユーザーで販売一覧を開き、対象月を変更すると選んだ月のデータに切り替わる](images/apexlang-setup/admin-app-run-ready.png)

[全体図の位置](#setup-map) **ブラウザーで確認用アプリを開き、APEX実行用ユーザーでログイン**。一覧が表示されることを確認します。

1. App Builderで確認用アプリを開き、**Shared Components → Authentication Schemes** で **Oracle APEX Accounts** が現在の認証方式になっていることを確認します。Page Designerで一覧ページの認証設定が **Page Requires Authentication** であることも確認します。
2. **Run Application** で実行URLを控えます。セッションIDを外したURLをプライベートウィンドウで開き、手順3の実行用ユーザーでログインします。
3. 販売一覧が表示され、対象月を変更すると一覧が切り替わることを確認します。再配置も試す場合は、見た目を一つ変え、同じワークスペース・スキーマ・アプリID・別名で取り込み直します。同じURLを開いて変更を確かめます。

   ![再配置の例。同じ実行URLで販売一覧を開き、画面の変更が反映されたことを確認](images/apexlang-setup/app-before-after.png)

参加者ごとに専用の実行用ユーザーを登録する構成では、別のワークスペースにだけ登録した演習ユーザーで、対象アプリにログインできないことも確認します。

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

**この工程の完了形**　参加者が自分の割り当てを確認でき、当日のPCから本人のDBユーザーでログインできます。

![設定担当者が接続先と割り当てを渡し、参加者が当日のPCでSQLclにログインして自分のDBユーザー名を確認する](images/apexlang-setup/admin-handoff.png)

[全体図の位置](#setup-map) **SQLclの接続先・ワークスペース・実行用ユーザー・アプリ**。確認用の1組で動作したら、参加者に割り当てを伝えます。

- [参加者ガイド](apexlang.md)と、割り当てたワークスペース・解析スキーマ・アプリID・別名を案内します。アプリを事前に配置した場合は、セッションIDを外した実行URLも渡します。
- ウォレットZIPと各自のログイン情報は、用途を添えて指定の経路で本人に渡します。実際の接続情報やパスワードはGitHubに載せません。
- 開催前に参加者のPCと回線からSQLclで接続し、本人のDBユーザー名が返ることを確認します。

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
