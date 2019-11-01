if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PE_公休ｼﾌﾄ登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PE_公休ｼﾌﾄ登録]
GO

SET QUOTED_IDENTIFIER ON 
GO

SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PE_公休ｼﾌﾄ登録
	 @KigyoCd 	int				/* 企業CD */
	,@SyainCd 	int				/* 社員CD */
	,@DateFrom	varchar(10)		/* 対象日付FROM */
	,@DateTo 	varchar(10)		/* 対象日付TO */
	,@UserID 	varchar(8)		/* ﾕｰｻﾞID */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PE_公休ｼﾌﾄ登録
//  機能概要	: ｼﾌﾄﾃﾞｰﾀ(E_勤怠F/E_人員配置F)に公休ﾃﾞｰﾀを登録する
//  引数		: 企業CD, 社員CD, 対象日付FROM, 対象日付TO, ﾕｰｻﾞID
//  戻り値		: 0(正常) / 1(異常)
//  備考		: 給与区分が月給、かつ月給に設定がある場合のみ実行する
//  更新履歴　	: 2012/10/10 Rev 1.0.0 by 福岡
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

/* 共通変数 */
DECLARE @varSysDate			varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @varNewTenpoDate	varchar(10)		/* 新店舗開始日 */
DECLARE @numTenpoCd 		numeric(4,0)	/* 店舗CD */
DECLARE @numNewTenpoCd 		numeric(4,0)	/* 新店舗CD */
DECLARE @numBusyoCd 		numeric(4,0)	/* 部署CD */
DECLARE @numNewBusyoCd 		numeric(4,0)	/* 新部署CD */
DECLARE @varNewTankaDate	varchar(10)		/* 新単価開始日 */
DECLARE @numGekkyuu 		numeric(7,0)	/* 月給 */
DECLARE @numNewGekkyuu 		numeric(7,0)	/* 新月給 */

/*------------------*/
/*       処理       */
/*------------------*/

--◆社員情報の取得◆
SELECT
	@varNewTenpoDate = 新店舗開始日
	,@numTenpoCd = 店舗CD
	,@numNewTenpoCd = 新店舗CD
	,@numBusyoCd = 部署CD
	,@numNewBusyoCd = 新部署CD
	,@varNewTankaDate = 新単価開始日
	,@numGekkyuu = 月給
	,@numNewGekkyuu = 新月給
FROM
	M_社員
WHERE
	企業CD = @KigyoCd
AND
	社員CD = @SyainCd
AND
	給与区分 = 0
IF @@error <> 0 GOTO Error_RollBack

--◆月給者以外は処理終了◆
IF @numTenpoCd IS NULL RETURN 0

SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

BEGIN TRANSACTION	/* トランザクション */

--◆E_勤怠Fの登録◆
	INSERT INTO E_勤怠F(
			企業CD
			,社員CD
			,年月日
			,店舗CD
			,部署CD
			,勤務区分
			,出勤時間
			,退勤時間
			,休憩1開始時間
			,休憩1終了時間
			,休憩2開始時間
			,休憩2終了時間
			,休憩3開始時間
			,休憩3終了時間
			,実労働時間
			,全休憩時間
			,残業時間
			,ﾕｰｻﾞID
			,更新日付)
	(
		SELECT
			@KigyoCd
			,@SyainCd
			,年月日_新旧.年月日
			,年月日_新旧.店舗CD
			,年月日_新旧.部署CD
			,2
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,''
			,0
			,0
			,0
			,@UserID
			,@varSysDate
		FROM
			(SELECT
				年月日
				,CASE
					WHEN
						@varNewTenpoDate <= Z_年月日.年月日
					THEN
						@numNewTenpoCd
					ELSE
						@numTenpoCd
				END AS 店舗CD
				,CASE
					WHEN
						@varNewTenpoDate <= Z_年月日.年月日
					THEN
						@numNewBusyoCd
					ELSE
						@numBusyoCd
				END AS 部署CD
				,CASE
					WHEN
						@varNewTankaDate <= Z_年月日.年月日
					THEN
						@numNewGekkyuu
					ELSE
						@numGekkyuu
				END AS 月給
			FROM
				Z_年月日
			WHERE
				Z_年月日.年月日 >= @DateFrom
			AND
				Z_年月日.年月日 <= @DateTo
			) 年月日_新旧
		LEFT JOIN
			E_勤怠F
		ON
			年月日_新旧.年月日 = E_勤怠F.年月日
		AND
			E_勤怠F.企業CD = @KigyoCd
		AND
			E_勤怠F.社員CD = @SyainCd
		WHERE
			E_勤怠F.年月日 IS NULL
		AND
			年月日_新旧.月給 > 0
	)
	IF @@error <> 0 GOTO Error_RollBack

--◆E_人員配置Fの登録◆
	INSERT INTO E_人員配置F(
			企業CD
			,社員CD
			,年月日
			,店舗CD
			,部署CD
			,勤務区分
			,出勤時間
			,退勤時間
			,労働時間
			,人件費
			,ﾕｰｻﾞID
			,更新日付)
	(
		SELECT
			@KigyoCd
			,@SyainCd
			,年月日_新旧.年月日
			,年月日_新旧.店舗CD
			,年月日_新旧.部署CD
			,2
			,''
			,''
			,0
			,0
			,@UserID
			,@varSysDate
		FROM
			(SELECT
				年月日
				,CASE
					WHEN
						@varNewTenpoDate <= Z_年月日.年月日
					THEN
						@numNewTenpoCd
					ELSE
						@numTenpoCd
				END AS 店舗CD
				,CASE
					WHEN
						@varNewTenpoDate <= Z_年月日.年月日
					THEN
						@numNewBusyoCd
					ELSE
						@numBusyoCd
				END AS 部署CD
				,CASE
					WHEN
						@varNewTankaDate <= Z_年月日.年月日
					THEN
						@numNewGekkyuu
					ELSE
						@numGekkyuu
				END AS 月給
			FROM
				Z_年月日
			WHERE
				Z_年月日.年月日 >= @DateFrom
			AND
				Z_年月日.年月日 <= @DateTo
			) 年月日_新旧
		LEFT JOIN
			E_人員配置F
		ON
			年月日_新旧.年月日 = E_人員配置F.年月日
		AND
			E_人員配置F.企業CD = @KigyoCd
		AND
			E_人員配置F.社員CD = @SyainCd
		WHERE
			E_人員配置F.年月日 IS NULL
		AND
			年月日_新旧.月給 > 0
	)
	IF @@error <> 0 GOTO Error_RollBack

COMMIT TRANSACTION			/* コミット */

RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

