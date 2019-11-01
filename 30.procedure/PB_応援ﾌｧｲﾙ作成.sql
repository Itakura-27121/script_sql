if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_応援ﾌｧｲﾙ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PB_応援ﾌｧｲﾙ作成]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE PROCEDURE PB_応援ﾌｧｲﾙ作成
	 @KigyoCd int				/* 企業CD */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PB_応援ﾌｧｲﾙ作成
//  版数		: 001
//  機能概要	: 応援ﾌｧｲﾙの自動作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/09/10 Rev 1.0.0 by 山村
//  更新履歴　	: 2005/03/01 Rev 5.4.1 項目(実労働時間,単価1～4時間,残業時間,人件費) by 土谷
//  更新履歴　	: Rev 17.8.23  旧勤怠タイムレコーダー(abv010)を使用している企業およびインデックスが効くよう並び順変更 by tamura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @R_value		int				/* 戻り値 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

	BEGIN TRANSACTION	/* トランザクション */

IF @KigyoCd=0
BEGIN

	INSERT INTO B_応援F (
						企業CD,
						社員CD,
						年月日,
						店舗CD,
						部署CD,
						応援開始時間,
						応援終了時間,
						実労働時間,
						単価1時間,
						単価2時間,
						単価3時間,
						単価4時間,
						残業時間,
						人件費,
						ﾕｰｻﾞID,
						更新日付)
				SELECT  B_勤怠F.企業CD,
						B_勤怠F.社員CD,
						B_勤怠F.年月日,
						B_勤怠F.入力店舗CD,
						B_勤怠F.部署CD,
						B_勤怠F.出勤時間,
						B_勤怠F.退勤時間,
						B_勤怠F.実労働時間,
						B_勤怠F.単価1時間,
						B_勤怠F.単価2時間,
						B_勤怠F.単価3時間,
						B_勤怠F.単価4時間,
						B_勤怠F.残業時間,
						B_勤怠F.人件費,
						'GBP070',
						@varSysDate
				FROM B_勤怠F LEFT JOIN B_応援F ON
						B_勤怠F.企業CD = B_応援F.企業CD 
					AND B_勤怠F.社員CD = B_応援F.社員CD
					AND B_勤怠F.年月日 = B_応援F.年月日
				WHERE B_勤怠F.企業CD IN (28622800,9026366)
					AND B_勤怠F.入力店舗CD<>B_勤怠F.店舗CD
					AND B_勤怠F.出勤時間 <> ''
					AND B_勤怠F.退勤時間 <> ''
					AND B_勤怠F.応援ﾌﾗｸﾞ = 0
					AND B_応援F.企業CD IS NULL


		IF @@error <> 0 GOTO Error_RollBack

END

ELSE
BEGIN

	INSERT INTO B_応援F (
						企業CD,
						社員CD,
						年月日,
						店舗CD,
						部署CD,
						応援開始時間,
						応援終了時間,
						実労働時間,
						単価1時間,
						単価2時間,
						単価3時間,
						単価4時間,
						残業時間,
						人件費,
						ﾕｰｻﾞID,
						更新日付)
				SELECT  B_勤怠F.企業CD,
						B_勤怠F.社員CD,
						B_勤怠F.年月日,
						B_勤怠F.入力店舗CD,
						B_勤怠F.部署CD,
						B_勤怠F.出勤時間,
						B_勤怠F.退勤時間,
						B_勤怠F.実労働時間,
						B_勤怠F.単価1時間,
						B_勤怠F.単価2時間,
						B_勤怠F.単価3時間,
						B_勤怠F.単価4時間,
						B_勤怠F.残業時間,
						B_勤怠F.人件費,
						'GBP070',
						@varSysDate
				FROM B_勤怠F LEFT JOIN B_応援F ON
						B_勤怠F.企業CD = B_応援F.企業CD 
					AND B_勤怠F.社員CD = B_応援F.社員CD
					AND B_勤怠F.年月日 = B_応援F.年月日
				WHERE B_勤怠F.企業CD = @KigyoCd
					AND B_勤怠F.入力店舗CD<>B_勤怠F.店舗CD
					AND B_勤怠F.出勤時間 <> ''
					AND B_勤怠F.退勤時間 <> ''
					AND B_勤怠F.応援ﾌﾗｸﾞ = 0
					AND B_応援F.企業CD IS NULL
					

		IF @@error <> 0 GOTO Error_RollBack

END

	UPDATE B_勤怠F SET 	応援ﾌﾗｸﾞ = 1,
						ﾕｰｻﾞID = 'GBP070',
						更新日付 = @varSysDate
	FROM B_勤怠F LEFT JOIN B_応援F ON
						B_勤怠F.企業CD = B_応援F.企業CD 
					AND B_勤怠F.社員CD = B_応援F.社員CD
					AND B_勤怠F.年月日 = B_応援F.年月日
				WHERE B_応援F.ﾕｰｻﾞID = 'GBP070'
					AND B_応援F.更新日付 = @varSysDate

		IF @@error <> 0 GOTO Error_RollBack

	COMMIT TRANSACTION		/* コミット */
	RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 99



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

