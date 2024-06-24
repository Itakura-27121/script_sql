SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_会計連携DL_W_一時保存_伝票データ作成_伝票単位
GO

CREATE  PROCEDURE PS_会計連携DL_W_一時保存_伝票データ作成_伝票単位
	@createDateTime		varchar(19),		/* 作成日時（yyyy/MM/dd HH:mm:ss） */
	@aspitId			varchar(60),		/* AspitID */
	@serverName         varchar(20),		/* サーバー名 */
	@kigyoCode			numeric(8, 0),		/* 処理対象企業CD */
	@targetDate			varchar(10)	,		/* 処理対象日（yyyy/MM/dd） */
	@seikyuApproveData	numeric(1, 0)		/* 請求書システム承認済データ抽出 (0:抽出無し,1:抽出有り) */
AS
/************************************************************************
 *  オブジェクト: [PS_会計連携DL_W_一時保存_伝票データ作成_伝票単位]
 *  機能概要    : S_仕入伝票から [W_一時保存_伝票データ] に伝票単位のデータを登録する。
 *  引数        : @createDateTime        : 作成日時（yyyy/MM/dd HH:mm:ss）
 *              : @aspitID               : AspitID
 *              : @kigyoCode             : 処理対象企業CD
 *              : @targetDate            : 処理対象日（yyyy/MM/dd）
 *              : @seikyuApproveData     : 請求書システム承認済データ抽出 (0:抽出無し,1:抽出有り)
 *  戻り値      : エラーコード（正常時 0）
 *  備考        : タイムアウトエラーを避けるため、対象期間指定は単日指定とする。
 *              : ★★"[ASPITDBEXT2019].[aspit_seikyu]."とべた書きしている箇所があるため、リリース時は環境に合わせて書き換えの必要有★★
 *  更新履歴    : Rev 19.11.28 No.26 会計連携ダウンロードタイムアウトエラーの改善（s-1011） 新規作成 by 松尾
 *              : Rev 24.05.08 V2A9-981 会計連携ダウンロード 承認済み請求データの抽出（s-1287） by 山下
 ************************************************************************/

SET NoCount ON

DECLARE @intError int	/* エラーコード */

INSERT INTO [W_一時保存_伝票データ]
	( [作成日時]
	,[SESSIONID]
	,[サーバー名]
	,[企業CD]
	,[企業伝票番号]
	,[店舗CD]
	,[部門CD]
	,[仕入先CD]
	,[仕入先営業所CD]
	,[科目CD]
	,[発注日]
	,[仕入日]
	,[精算仕入日]
	,[伝票区分]
	,[支払区分]
	,[店舗伝票合計金額]
	,[店舗伝票外税対象金額]
	,[店舗伝票外税消費税金額]
	,[店舗伝票内税消費税金額]
	,[伝票合計金額]
	,[伝票外税対象金額]
	,[伝票外税消費税金額]
	,[伝票内税消費税金額]
	,[備考]
	,[旧税率ﾌﾗｸﾞ]
	,[店舗伝票外税対象金額_標準税率対象]
	,[店舗伝票外税対象金額_軽減税率対象]
	,[店舗伝票外税消費税金額_標準税率対象]
	,[店舗伝票外税消費税金額_軽減税率対象]
	,[店舗伝票内税対象金額_標準税率対象]
	,[店舗伝票内税対象金額_軽減税率対象]
	,[店舗伝票内税消費税金額_標準税率対象]
	,[店舗伝票内税消費税金額_軽減税率対象]
	,[店舗伝票非課税対象金額]
	,[伝票外税対象金額_標準税率対象]
	,[伝票外税対象金額_軽減税率対象]
	,[伝票外税消費税金額_標準税率対象]
	,[伝票外税消費税金額_軽減税率対象]
	,[伝票内税対象金額_標準税率対象]
	,[伝票内税対象金額_軽減税率対象]
	,[伝票内税消費税金額_標準税率対象]
	,[伝票内税消費税金額_軽減税率対象]
	,[伝票非課税対象金額]
	,[消費税率]
	,[消費税率_軽減]
	,[行番号]
	)
SELECT @createDateTime		AS 作成日時
	,@aspitId				AS SESSIONID
	,@serverName			AS サーバー名
	,HF.[企業CD]
	,HF.[企業伝票番号]
	,HF.[店舗CD]
	,HF.[部門CD]
	,HF.[仕入先CD]
	,HF.[仕入先営業所CD]
	,HF.[科目CD]
	,HF.[発注日]
	,HF.[仕入日]
	,HF.[精算仕入日]
	,HF.[伝票区分]
	,HF.[支払区分]
	,HF.[店舗伝票合計金額]
	,HF.[店舗伝票外税対象金額]
	,HF.[店舗伝票外税消費税金額]
	,ｻﾌﾞHF.[店舗伝票内税消費税金額]
	,HF.[伝票合計金額]
	,HF.[伝票外税対象金額]
	,HF.[伝票外税消費税金額]
	,ｻﾌﾞHF.[伝票内税消費税金額]
	,HF.[備考]
	,HF.[旧税率ﾌﾗｸﾞ]
	,HF.[店舗伝票外税対象金額_標準税率対象]
	,HF.[店舗伝票外税対象金額_軽減税率対象]
	,HF.[店舗伝票外税消費税金額_標準税率対象]
	,HF.[店舗伝票外税消費税金額_軽減税率対象]
	,ｻﾌﾞHF.[店舗伝票内税対象金額_標準税率対象]
	,ｻﾌﾞHF.[店舗伝票内税対象金額_軽減税率対象]
	,ｻﾌﾞHF.[店舗伝票内税消費税金額_標準税率対象]
	,ｻﾌﾞHF.[店舗伝票内税消費税金額_軽減税率対象]
	,ｻﾌﾞHF.[店舗伝票非課税対象金額]
	,HF.[伝票外税対象金額_標準税率対象]
	,HF.[伝票外税対象金額_軽減税率対象]
	,HF.[伝票外税消費税金額_標準税率対象]
	,HF.[伝票外税消費税金額_軽減税率対象]
	,ｻﾌﾞHF.[伝票内税対象金額_標準税率対象]
	,ｻﾌﾞHF.[伝票内税対象金額_軽減税率対象]
	,ｻﾌﾞHF.[伝票内税消費税金額_標準税率対象]
	,ｻﾌﾞHF.[伝票内税消費税金額_軽減税率対象]
	,ｻﾌﾞHF.[伝票非課税対象金額]
	,ｻﾌﾞHF.[消費税率]
	,ｻﾌﾞHF.[消費税率_軽減]
	,1	AS 行番号
FROM [S_仕入伝票HF] AS HF
LEFT JOIN [S_仕入伝票ｻﾌﾞHF] AS ｻﾌﾞHF
	ON HF.[企業CD]       = ｻﾌﾞHF.[企業CD]
	AND HF.[企業伝票番号] = ｻﾌﾞHF.[企業伝票番号]
	WHERE HF.[企業CD]     = @kigyoCode
	AND HF.[精算仕入日] = @targetDate
	AND (@seikyuApproveData <> 1
		OR EXISTS ( 
			SELECT
				* 
			FROM
				[ASPITDBEXT2019].[aspit_seikyu].[dbo].[T_ASPIT請求明細] AS TASPIT WITH(NOLOCK)
			WHERE
				TASPIT.[発行元CD] = HF.仕入先CD
				AND TASPIT.[発行元営業所CD] IN (0, HF.仕入先営業所CD)
				AND TASPIT.[発行元部門CD] = 0
				AND TASPIT.[発行先CD]  = HF.[企業CD]
				AND TASPIT.[発行先店舗CD]  IN (0, HF.[店舗CD])
				AND TASPIT.[発行先部門CD]  IN (0, HF.[部門CD])
				AND TASPIT.発行先科目CD = 0
				AND TASPIT.利用者区分  = 2
				AND TASPIT.[取引日付] = HF.[精算仕入日]
				AND TASPIT.[伝票番号]  = HF.[企業伝票番号]
				AND EXISTS ( 
				--請求書発行システムで承認完了したデータのみを抽出
					SELECT
						* 
					FROM
						[ASPITDBEXT2019].[aspit_seikyu].[dbo].[T_公開請求] WITH(NOLOCK)
					WHERE
						TASPIT.発行元CD = [T_公開請求].階層1CD 
						AND TASPIT.請求書番号 = [T_公開請求].請求書番号
						AND [T_公開請求].受取ｽﾃｰﾀｽ = 4
						AND [T_公開請求].最新ﾌﾗｸﾞ = 1
						AND [T_公開請求].削除ﾌﾗｸﾞ = 0
						AND [T_公開請求].受取先利用者区分 =3
				)
				AND NOT EXISTS ( 
				--受発注と請求書発行システムで消費税計算単位が異なる企業仕入先の場合、データ抽出は行わない
				--『消費税計算単位』=1（企業単位）かつ『請求書出力パターン』＝D（発行元営業所>発行先企業）の場合、消費税計算単位が異なると判断
					SELECT
						* 
					FROM
						[ASPITDBEXT2019].[aspit_seikyu].[dbo].[M_請求書発行個別設定] WITH(NOLOCK)
					WHERE
						TASPIT.発行元CD = [M_請求書発行個別設定].階層1CD 
						AND TASPIT.発行先CD = [M_請求書発行個別設定].受取階層1CD
						AND [M_請求書発行個別設定].利用者区分 = 2
						AND [M_請求書発行個別設定].受取利用者区分 = 3
						AND [M_請求書発行個別設定].消費税計算単位 = 1
						AND [M_請求書発行個別設定].請求書出力ﾊﾟﾀｰﾝ = 'D'
					
				)
		)
	)
SET @intError = @@ERROR
RETURN @intError
GO

SET QUOTED_IDENTIFIER OFF 
GO

SET ANSI_NULLS ON 	
GO