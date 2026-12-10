# 申請ポータル演習｜事前準備とトラブル対応

[参加者向け手順へ戻る](apexlang-portal.md)

<a id="prepare"></a>

## 当日の前に準備する

演習と同じPC、回線、OSユーザーで確認します。初回版の表示まで済ませ、別の予行用アプリと非公開リポジトリでも[参加者向け手順](apexlang-portal.md)を通します。

1. [演習キット（ZIP）](downloads/apexlang-portal-kit.zip)を **Download raw file** で取得して展開します。直下の `seed.sql` と、`app/application.apx` を確認します。
2. 本人が操作できる端末で `sql -version`、`java -version`、`git --version` を確認します。この教材の目安はSQLcl 26.3.0以上、Java 17または21です。Windowsで専用の起動方法を使う場合は、その方法で予行します。[PCのセットアップ](apexlang.md#事前準備pcに用意するもの)
3. [APEXと接続](#accounts)、[デモデータと初回配置](#initial-import)、[GitとPR](#git-setup)を準備します。講師は以下を手元の案内にまとめます。

| 控える項目 | 確認する値 |
| --- | --- |
| DB接続 | 演習用ADBの `DB_UNIQUE_NAME`、TLS／mTLS、解析スキーマ用のDBユーザー、実測したAPEXリリース |
| 配置先 | ワークスペース、解析スキーマ、アプリID、別名、実行URL |
| Git | 演習用Privateリポジトリ、基準版のコミット、作業者のクローンのフルパス |

パスワードは本人がサインイン画面またはSQLclの `Password?` に入力します。ウォレットZIPは演習用のGitリポジトリの外に保存します。パスワードはチャットやコマンド行に書きません。

<a id="accounts"></a>

## APEXのワークスペースとアカウント

| 開く画面 | 使うアカウント |
| --- | --- |
| APEX管理サービス | 対象ADBの管理者。DB資格情報で入る画面では対象ADBの `ADMIN` |
| App Builder | 対象ワークスペースの開発者。画面の認証方式に対応する資格情報 |
| SQLcl | ワークスペースに割り当てた解析スキーマのDBユーザー |
| 配置後の申請ポータル | 演習用の実行ユーザー |

1. 対象ADBから **Launch APEX** を開きます。演習用ワークスペースがなければ、管理サービスの **Create Workspace** で作成します。既存の演習用DBユーザーを割り当てる場合は **Existing Schema**、新しいスキーマを作る場合は **New Schema** を選びます。新規スキーマのDBパスワードを設定する欄がある場合は、開発用ユーザーと区別します。
2. 管理サービスの **Manage Workspaces → Workspace Actions → Manage Workspace to Schema Assignments** で割り当てを確認します。通常のサインイン画面から開発者で **App Builder** が開くことも確認します。
3. 実行用ユーザーがなければ、ワークスペース管理者が **Administration → Manage Users and Groups → Create User** で登録します。管理者と開発者はオフにし、アカウントは **Unlocked** にします。実際のログインは配置後に確認します。

[設定担当者ガイド](apexlang-instructor.md#設定の全体図) · [Oracle公式｜開発者アカウント](https://docs.oracle.com/ja-jp/iaas/autonomous-database-serverless/doc/apex-create-accounts.html)

<a id="sqlcl-check"></a>

## 本人が操作する端末でSQLclに接続する

OCIの **データベース接続** で方式を確認します。mTLSならウォレットZIPとTNS名、TLSならTLS用の接続文字列を用意します。本人の端末で `sql /nolog` を起動し、`SQL>` に選んだ方式のコマンドを貼ります。

```sql
-- mTLS
connect -cloudconfig "ウォレットZIPのフルパス" DBユーザー@TNS名

-- TLS
connect DBユーザー@"(description=...)"
```

`Password?` には解析スキーマのDBパスワードを入力します。`Connected.` の後、同じ `SQL>` で照合します。

```sql
select sys_context('USERENV','DB_UNIQUE_NAME') as db_unique_name,
       sys_context('USERENV','SESSION_USER') as db_user,
       sys_context('USERENV','CURRENT_SCHEMA') as current_schema
from dual;
select version_no from apex_release;
```

**次へ進む条件**　ADB識別値が準備時の値と一致し、DBユーザーと現在のスキーマがワークスペースに割り当てた解析スキーマと一致する。ADB識別値が未確認なら、対象ADBの **Database Actions → SQL** で同じ識別値を取得して照合します。照合後は投入・取り込みが終わるまで同じSQLclを使います。

<details>
<summary>接続を保存できる環境の場合</summary>

組織のルールでDBパスワードのローカル保存が許可されている場合は、`connect` の直後に `-save workshop-portal -savepwd` を付けて接続し、`connmgr list` で登録を確認します。接続名が使用済みの場合は別名を選びます。次回は同じPC・OSユーザーで `sql -L -name workshop-portal` から入り、接続先を再照合します。保存しない場合は本文のコマンドを使います。

[Oracle公式｜SQLclの接続管理](https://docs.oracle.com/cd/G37241_01/sqcug/managing-stored-connections.html)

</details>

<a id="initial-import"></a>

## デモデータを入れ、初回版を配置する

1. 接続先と解析スキーマが一致したSQLclで、ZIPに入っていた `seed.sql` を実行します。**ADMINで接続できても投入へは進めません。スクリプトの拒否条件を残し、演習用DBユーザーで接続し直してください。** 北支店と西支店が各2件と表示されれば次へ進みます。

   ```sql
   @"seed.sqlのフルパス" 解析スキーマ名 DB_UNIQUE_NAME
   ```

2. 管理サービスの **Manage Workspaces → Manage Applications → Application Attributes** で、ワークスペースの絞り込みを解除して候補IDを完全一致で確認します。別名は演習ワークスペース内で大小文字を区別せず確認します。空きを確認できない場合は管理者に割り当てを依頼します。
3. 同じSQLclで変更前の `app` の定義を検査します。教材の `mmdVersion` はそのまま使います。

   ```sql
   apex validate -input "appのフルパス" -workspace ワークスペース名
   ```

   `Validation successful.` が出た後に、確認済みのIDと別名を指定して取り込みます。

   ```sql
   apex import -input "appのフルパス" -workspace ワークスペース名 -schema 解析スキーマ名 -id アプリID -alias 別名
   ```

<a id="runtime"></a>

**初回版の確認**　`Import successful.` と指定したIDを確認します。App Builderで対象アプリを開いて **Run Application** を押します。実行用APEXユーザーでサインインし、「申請一覧」と北支店・西支店の各2件が表示されたら、実行URLを控えて[参加者向け手順1](apexlang-portal.md#1-初回版を開く)へ進みます。サインインで止まる場合は、実行URLと実行用ユーザーの登録先、ロック状態を確認します。

**確認済みの範囲**　APEX 26.2.1の予行環境では、配布した定義の初回取り込み、見出し変更後の同一アプリへの再取り込み、実行画面の4件、ドラフトPRの1行差分を確認しました。26.1への実機取り込みは未確認です。異なる環境では、許可された予行先で同じ確認を行い、リリース、SQLclの版、取り込み結果と画面表示を控えます。

<a id="git-setup"></a>

## 非公開リポジトリと基準版をそろえる

- リポジトリがなければ、管理者がGitHubの **New repository** で演習用の組織と **Private** を選びます。空のリポジトリへ初期登録する場合は、作成時のREADMEなどの自動追加を外します。
- 演習用のPrivateリポジトリの `main` に、初回配置と同じ版の `app/` の中身を登録します。`application.apx` がGitルートの直下に来る構成です。登録対象は `.apex`、`application.apx`、`deployments`、`page-groups.apx`、`pages`、`shared-components`、存在する場合は `supporting-objects` です。
- 既存クローンは `git rev-parse --show-toplevel` と `git remote get-url --push origin` で場所と送信先を確認します。対象のPrivateリポジトリ、`main` の定義、ローカルの作業状態が一致していれば、そのクローンを使います。新規クローンはZIPの展開先と別のフォルダに置きます。
- 作業者本人のアカウントで作業ブランチをプッシュし、PRを作成できることを事前に確認します。権限や送信先が合わない場合は、GitHubの表示とエラーを管理者に伝えます。復旧後は[参加者向け手順1](apexlang-portal.md#1-初回版を開く)から確認し、作業ブランチまで用意済みなら[手順2](apexlang-portal.md#2-見出しを1行変える)で差分を照合します。

[GitHub公式｜ローカルのコードをGitHubに追加](https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github)

<a id="troubleshooting"></a>

## 止まったときに確認する

| 症状 | 確認すること | 戻る場所 |
| --- | --- | --- |
| `Password?` が表示されない | 本人が入力できる端末と対象タブを開く。SQLclの起動元と接続方式を確認する。プロンプトが表示されてから入力する。 | [SQLcl接続](#sqlcl-check) |
| `ORA-01017` または `SP2-0640` が出る | 対象ADB、接続方式、解析スキーマの割り当てとDBユーザーの状態を確認する。認証を繰り返す前に管理者に確認する。 | [SQLcl接続](#sqlcl-check) |
| App Builderが開かない | ユーザー欄と認証方式を見て、管理者が開発者の登録先・権限・ロック状態を照合する。資格情報の変更が必要なら演習環境の管理者に相談する。 | [アカウント](#accounts) |
| 検査・取り込みで止まる | 定義のパス、接続先、ワークスペース、解析スキーマ、IDと別名を照合する。検査成功・取り込み成功・実行画面はそれぞれ確認する。 | [初回配置](#initial-import)・[再取り込み](apexlang-portal.md#3-同じアプリに反映する) |
| SQLclで日本語が崩れる | 使用端末で件数を確認し、実行画面でも支店名と各2件を照合する。 | [初回版の確認](#runtime) |
| プッシュ・PRができない | Privateリポジトリの組織名、`origin` と作業者の権限を照合する。ローカルでは `git diff main -- pages/p00001-home.apx` で見出しを確認できる。 | [GitとPR](#git-setup) |

ADBの確認に時間がかかる場合は、[PCだけの演習](apexlang-portal.md#pcだけで見出しの変更を試す)で見出しの差分を確認し、実機への反映は接続が整ってから再開します。
