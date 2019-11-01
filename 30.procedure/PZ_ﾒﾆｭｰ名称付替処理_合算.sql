if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_ﾒﾆｭｰ名称付替処理_合算]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_ﾒﾆｭｰ名称付替処理_合算]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_ﾒﾆｭｰ名称付替処理_合算

	@KigyoCd 							numeric(8,0),		/* 企業CD */
	@TenpoCd 							numeric(4,0),		/* 店舗CD */
	@OldUriDate 						varchar(10),		/* 旧売上日 */
	@NewUriDate 						varchar(10),		/* 新売上日 */
	@UpdFlg		 						int,				/* 更新ﾌﾗｸﾞ(0:営業日確定,1:売上日更新) */
	@UserID 							varchar(8),			/* ﾕｰｻﾞID */
	@TimeStump 							varchar(19),		/* 更新日付 */
	@strcUpdCheckTime					varchar(19),		/* 他ユーザ更新チェック用時間 */
	@WkSessionId						varchar(20),		/* WKｾｯｼｮﾝID */
	@numcMenuKbn						numeric(1,0)		/* メニュー設定区分 */
	
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_ﾒﾆｭｰ名称付替処理_合算
//  版数      : 001
//  機能概要  : 新売上日にﾒﾆｭｰを再設定して登録
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError 1:重複 2:他ユーザ更新)
//  備考      : 
//  更新履歴  : Rev 13.3.19 by tamura 新規作成
//            : Rev 15.6.5  by tamura 業態ﾒﾆｭｰ運用の場合、メニュー名称が空になる不具合対応
//            : Rev 16.12.27 No.16_063 TECPOSでメニュー設定区分正常化対応(s-3) 引数にﾒﾆｭｰ設定区分を追加 by 佐藤
//            : Rev 18.7.12  No.18_034 売上データダウンロード項目追加の件②(s-853) by 八太
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------*/
/*  変数定義  */
/*------------*/
DECLARE @intError			int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @numChkData			numeric(8,0)	/* ﾃﾞｰﾀ存在ﾁｪｯｸ用 */

DECLARE @intwCnt			int				/* ﾚｺｰﾄﾞ件数 */
DECLARE @varSysDate						varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @strCheckTableUpdTime			varchar(19)		/* 他ユーザ更新チェック用各テーブル更新日付 */

	-- SYSTEM日付取得
	SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')


	IF @numcMenuKbn = 0
	--●●●●●●●●●●●●●●●●●●●●
	-- ●●●●●ﾒﾆｭｰ付替無 ﾛｰｶﾙ優先●●●●●
	--●●●●●●●●●●●●●●●●●●●●
		BEGIN
		
		IF @UpdFlg = 0 
		-- ●●●●●営業日確定●●●●●
			BEGIN
			--◆◆◆◆◆A_日別ﾒﾆｭｰF◆◆◆◆◆
			--① A_日別ﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別ﾒﾆｭｰF
		     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
		    IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別ﾒﾆｭｰF 登録
					INSERT INTO A_日別ﾒﾆｭｰF
					    SELECT AK_日別ﾒﾆｭｰF.企業CD, AK_日別ﾒﾆｭｰF.店舗CD, @NewUriDate,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額, @UserID, @varSysDate
					      FROM AK_日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別ﾒﾆｭｰF.企業CD ,AK_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別ﾒﾆｭｰF 更新
					UPDATE A_日別ﾒﾆｭｰF SET 
					A_日別ﾒﾆｭｰF.数量 = (A_日別ﾒﾆｭｰF.数量 + WK_AK_日別ﾒﾆｭｰF.数量),
					A_日別ﾒﾆｭｰF.売価金額 = (A_日別ﾒﾆｭｰF.売価金額 + WK_AK_日別ﾒﾆｭｰF.売価金額),
					A_日別ﾒﾆｭｰF.原価金額 = (A_日別ﾒﾆｭｰF.原価金額 + WK_AK_日別ﾒﾆｭｰF.原価金額),
					A_日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_日別ﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_日別ﾒﾆｭｰF 
					INNER JOIN 
					(
					    SELECT AK_日別ﾒﾆｭｰF.企業CD, AK_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM AK_日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別ﾒﾆｭｰF.企業CD ,AK_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別ﾒﾆｭｰF
					ON A_日別ﾒﾆｭｰF.企業CD = WK_AK_日別ﾒﾆｭｰF.企業CD
					AND A_日別ﾒﾆｭｰF.店舗CD = WK_AK_日別ﾒﾆｭｰF.店舗CD
					AND A_日別ﾒﾆｭｰF.売上日 = WK_AK_日別ﾒﾆｭｰF.売上日
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別ﾒﾆｭｰF.売価 = WK_AK_日別ﾒﾆｭｰF.売価
					AND A_日別ﾒﾆｭｰF.原価 = WK_AK_日別ﾒﾆｭｰF.原価
					WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate

					IF @@error <> 0 GOTO Error_Proc

					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別ﾒﾆｭｰF
				    SELECT WK_AK_日別ﾒﾆｭｰF.企業CD, WK_AK_日別ﾒﾆｭｰF.店舗CD, @NewUriDate,
				           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           数量, 売価, 原価, 売価金額, 原価金額, @UserID, @varSysDate
				    FROM 
					(
					    SELECT AK_日別ﾒﾆｭｰF.企業CD, AK_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM AK_日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別ﾒﾆｭｰF.企業CD ,AK_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別ﾒﾆｭｰF
				     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd 
					AND NOT EXISTS 
					(SELECT * FROM A_日別ﾒﾆｭｰF 
					WHERE A_日別ﾒﾆｭｰF.企業CD = WK_AK_日別ﾒﾆｭｰF.企業CD 
					AND A_日別ﾒﾆｭｰF.店舗CD = WK_AK_日別ﾒﾆｭｰF.店舗CD 
					AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別ﾒﾆｭｰF.売価 = WK_AK_日別ﾒﾆｭｰF.売価
					AND A_日別ﾒﾆｭｰF.原価 = WK_AK_日別ﾒﾆｭｰF.原価
					)

					IF @@error <> 0 GOTO Error_Proc

				END

			--◆◆◆◆◆A_日別時間別ﾒﾆｭｰF◆◆◆◆◆
			--① A_日別ﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別時間別ﾒﾆｭｰF
		     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
		    IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別時間別ﾒﾆｭｰF
					INSERT INTO A_日別時間別ﾒﾆｭｰF
					    SELECT AK_日別時間別ﾒﾆｭｰF.企業CD, AK_日別時間別ﾒﾆｭｰF.店舗CD, @NewUriDate, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額, 
							   @UserID, @varSysDate
					      FROM AK_日別時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD ,AK_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別時間別ﾒﾆｭｰF 更新
					UPDATE A_日別時間別ﾒﾆｭｰF SET 
					A_日別時間別ﾒﾆｭｰF.O数量 = (A_日別時間別ﾒﾆｭｰF.O数量 + WK_AK_日別時間別ﾒﾆｭｰF.O数量),
					A_日別時間別ﾒﾆｭｰF.O売価金額 = (A_日別時間別ﾒﾆｭｰF.O売価金額 + WK_AK_日別時間別ﾒﾆｭｰF.O売価金額),
					A_日別時間別ﾒﾆｭｰF.O原価金額 = (A_日別時間別ﾒﾆｭｰF.O原価金額 + WK_AK_日別時間別ﾒﾆｭｰF.O原価金額),
					A_日別時間別ﾒﾆｭｰF.S数量 = (A_日別時間別ﾒﾆｭｰF.S数量 + WK_AK_日別時間別ﾒﾆｭｰF.S数量),
					A_日別時間別ﾒﾆｭｰF.S売価金額 = (A_日別時間別ﾒﾆｭｰF.S売価金額 + WK_AK_日別時間別ﾒﾆｭｰF.S売価金額),
					A_日別時間別ﾒﾆｭｰF.S原価金額 = (A_日別時間別ﾒﾆｭｰF.S原価金額 + WK_AK_日別時間別ﾒﾆｭｰF.S原価金額),
					A_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_日別時間別ﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_日別時間別ﾒﾆｭｰF 
					INNER JOIN 
					(SELECT AK_日別時間別ﾒﾆｭｰF.企業CD, AK_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
					      FROM AK_日別時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD ,AK_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別時間別ﾒﾆｭｰF
					ON A_日別時間別ﾒﾆｭｰF.企業CD = WK_AK_日別時間別ﾒﾆｭｰF.企業CD
					AND A_日別時間別ﾒﾆｭｰF.店舗CD = WK_AK_日別時間別ﾒﾆｭｰF.店舗CD
					AND A_日別時間別ﾒﾆｭｰF.売上日 = WK_AK_日別時間別ﾒﾆｭｰF.売上日
					AND A_日別時間別ﾒﾆｭｰF.売上時 = WK_AK_日別時間別ﾒﾆｭｰF.売上時
					AND A_日別時間別ﾒﾆｭｰF.売上分 = WK_AK_日別時間別ﾒﾆｭｰF.売上分
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別時間別ﾒﾆｭｰF.売価 = WK_AK_日別時間別ﾒﾆｭｰF.売価
					AND A_日別時間別ﾒﾆｭｰF.原価 = WK_AK_日別時間別ﾒﾆｭｰF.原価
					WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate 

					IF @@error <> 0 GOTO Error_Proc

					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別時間別ﾒﾆｭｰF
				    SELECT WK_AK_日別時間別ﾒﾆｭｰF.企業CD, WK_AK_日別時間別ﾒﾆｭｰF.店舗CD, @NewUriDate, 売上時, 売上分,
				           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, 
						   @UserID, @varSysDate
				    FROM 
					(SELECT AK_日別時間別ﾒﾆｭｰF.企業CD, AK_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
					      FROM AK_日別時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD ,AK_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別時間別ﾒﾆｭｰF
				     WHERE WK_AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND WK_AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					AND NOT EXISTS 
					(SELECT * FROM A_日別時間別ﾒﾆｭｰF 
					WHERE A_日別時間別ﾒﾆｭｰF.企業CD = WK_AK_日別時間別ﾒﾆｭｰF.企業CD
					AND A_日別時間別ﾒﾆｭｰF.店舗CD = WK_AK_日別時間別ﾒﾆｭｰF.店舗CD
					AND A_日別時間別ﾒﾆｭｰF.売上日 =  @NewUriDate
					AND A_日別時間別ﾒﾆｭｰF.売上時 = WK_AK_日別時間別ﾒﾆｭｰF.売上時
					AND A_日別時間別ﾒﾆｭｰF.売上分 = WK_AK_日別時間別ﾒﾆｭｰF.売上分
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別時間別ﾒﾆｭｰF.売価 = WK_AK_日別時間別ﾒﾆｭｰF.売価
					AND A_日別時間別ﾒﾆｭｰF.原価 = WK_AK_日別時間別ﾒﾆｭｰF.原価
					)			
					IF @@error <> 0 GOTO Error_Proc

				END	

			--◆◆◆◆◆A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
			--① A_日別ﾒﾆｭｰﾌﾘｰ集計F データ存在チェック
			SELECT @intwCnt = COUNT(*)
			FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
			IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別ﾒﾆｭｰﾌﾘｰ集計F 登録
					INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F(
						企業CD, 店舗CD, 売上日,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
						ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
						数量, 売価, 原価, 売価金額, 原価金額,
						ﾕｰｻﾞID, 更新日付
					)
					SELECT 
						WK_SUM.企業CD, WK_SUM.店舗CD, @NewUriDate,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
						WK_SUM.ﾌﾘｰ1集計CD, WK_SUM.ﾌﾘｰ2集計CD, WK_SUM.ﾌﾘｰ3集計CD,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
						VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
						VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
						数量, 売価, 原価, 売価金額, 原価金額,
						@UserID, @varSysDate
					FROM (
						SELECT
							SESSIONID, 作成日時,
							AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
						FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
							INNER JOIN WAK_履歴F
							        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
							       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
							       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
							       AND WAK_履歴F.新売上日 = @NewUriDate
							       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							       AND WAK_履歴F.SESSIONID = @WkSessionId
							       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
							AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
						GROUP BY 
							WAK_履歴F.SESSIONID,
							WAK_履歴F.作成日時,
							WAK_履歴F.新売上日,
							AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
							AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							売価, 原価
					) WK_SUM
					INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
					   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
					  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新
					UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F
					SET 
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 = 
							CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
							     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称
							     ELSE WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 
							     END,
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 = 
							CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
							     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称
							     ELSE WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 
							     END,
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称 = 
							CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
							     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
							     ELSE WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
							     END,
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 + WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量),
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 + WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額),
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 + WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額),
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID = @UserID,
						A_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付 = @varSysDate
					FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
						INNER JOIN (
							SELECT 
								WK_SUM.企業CD, WK_SUM.店舗CD, WK_SUM.売上日,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
								WK_SUM.ﾌﾘｰ1集計CD, WK_SUM.ﾌﾘｰ2集計CD, WK_SUM.ﾌﾘｰ3集計CD,
								VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.旧売上日,
								VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
								VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
								VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
								数量, 売価, 原価, 売価金額, 原価金額
							FROM (
								SELECT 
									SESSIONID, 作成日時,
									AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
								FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
									INNER JOIN WAK_履歴F
									        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
									       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
									       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
									       AND WAK_履歴F.新売上日 = @NewUriDate
									       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
									       AND WAK_履歴F.SESSIONID = @WkSessionId
									       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
								  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
								GROUP BY 
									WAK_履歴F.SESSIONID,
									WAK_履歴F.作成日時,
									WAK_履歴F.新売上日,
									AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
									AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									売価, 原価
							) AS WK_SUM
							INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
							   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
						) AS WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F
						  ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価
					WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
					  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd 
					  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate

					IF @@error <> 0 GOTO Error_Proc
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F(
						企業CD, 店舗CD, 売上日,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
						ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
						数量, 売価, 原価, 売価金額, 原価金額,
						ﾕｰｻﾞID, 更新日付
					)
					SELECT 
						WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, @NewUriDate,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
						ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
						数量, 売価, 原価, 売価金額, 原価金額, @UserID, @varSysDate
					FROM (
						SELECT 
							WK_SUM.企業CD, WK_SUM.店舗CD, WK_SUM.売上日,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
							WK_SUM.ﾌﾘｰ1集計CD, WK_SUM.ﾌﾘｰ2集計CD, WK_SUM.ﾌﾘｰ3集計CD,
							VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
							VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
							VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							数量, 売価, 原価, 売価金額, 原価金額
						FROM (
							SELECT 
								SESSIONID, 作成日時,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
								ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
								SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
							FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
								INNER JOIN WAK_履歴F
								        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
								       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
								       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
								       AND WAK_履歴F.新売上日 = @NewUriDate
								       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								       AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
							  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
							GROUP BY 
								WAK_履歴F.SESSIONID,
								WAK_履歴F.作成日時,
								WAK_履歴F.新売上日,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
								ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 
								売価, 原価
						) AS WK_SUM
							INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
							   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
							  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
					) AS WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F
					WHERE 企業CD = @KigyoCd 
					  AND 店舗CD = @TenpoCd 
						AND NOT EXISTS (
							SELECT * FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
							WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD 
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD 
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価
						)
					
					IF @@error <> 0 GOTO Error_Proc
					
				END
			
			--◆◆◆◆◆A_日別INOUTﾒﾆｭｰF◆◆◆◆◆
			--① A_日別INOUTﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別INOUTﾒﾆｭｰF
		     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
		    IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別ﾒﾆｭｰF 登録
					INSERT INTO A_日別INOUTﾒﾆｭｰF
					    SELECT AK_日別INOUTﾒﾆｭｰF.企業CD, AK_日別INOUTﾒﾆｭｰF.店舗CD, @NewUriDate,
					           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額, @UserID, @varSysDate
					      FROM AK_日別INOUTﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD ,AK_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別INOUTﾒﾆｭｰF 更新
					UPDATE A_日別INOUTﾒﾆｭｰF SET 
					A_日別INOUTﾒﾆｭｰF.数量 = (A_日別INOUTﾒﾆｭｰF.数量 + WK_AK_日別INOUTﾒﾆｭｰF.数量),
					A_日別INOUTﾒﾆｭｰF.売価金額 = (A_日別INOUTﾒﾆｭｰF.売価金額 + WK_AK_日別INOUTﾒﾆｭｰF.売価金額),
					A_日別INOUTﾒﾆｭｰF.原価金額 = (A_日別INOUTﾒﾆｭｰF.原価金額 + WK_AK_日別INOUTﾒﾆｭｰF.原価金額),
					A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_日別INOUTﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_日別INOUTﾒﾆｭｰF 
					INNER JOIN 
					(
					    SELECT AK_日別INOUTﾒﾆｭｰF.企業CD, AK_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM AK_日別INOUTﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD ,AK_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別INOUTﾒﾆｭｰF
					ON A_日別INOUTﾒﾆｭｰF.企業CD = WK_AK_日別INOUTﾒﾆｭｰF.企業CD
					AND A_日別INOUTﾒﾆｭｰF.店舗CD = WK_AK_日別INOUTﾒﾆｭｰF.店舗CD
					AND A_日別INOUTﾒﾆｭｰF.売上日 = WK_AK_日別INOUTﾒﾆｭｰF.売上日
					AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WK_AK_日別INOUTﾒﾆｭｰF.INOUT区分
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUTﾒﾆｭｰF.売価 = WK_AK_日別INOUTﾒﾆｭｰF.売価
					AND A_日別INOUTﾒﾆｭｰF.原価 = WK_AK_日別INOUTﾒﾆｭｰF.原価
					WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate

					IF @@error <> 0 GOTO Error_Proc

					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別INOUTﾒﾆｭｰF
				    SELECT WK_AK_日別INOUTﾒﾆｭｰF.企業CD, WK_AK_日別INOUTﾒﾆｭｰF.店舗CD, @NewUriDate,
				           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           数量, 売価, 原価, 売価金額, 原価金額, @UserID, @varSysDate
				    FROM 
					(
					    SELECT AK_日別INOUTﾒﾆｭｰF.企業CD, AK_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM AK_日別INOUTﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD ,AK_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別INOUTﾒﾆｭｰF
				     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd
					AND NOT EXISTS 
					(SELECT * FROM A_日別INOUTﾒﾆｭｰF 
					WHERE A_日別INOUTﾒﾆｭｰF.企業CD = WK_AK_日別INOUTﾒﾆｭｰF.企業CD 
					AND A_日別INOUTﾒﾆｭｰF.店舗CD = WK_AK_日別INOUTﾒﾆｭｰF.店舗CD 
					AND A_日別INOUTﾒﾆｭｰF.売上日 = WK_AK_日別INOUTﾒﾆｭｰF.売上日
					AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WK_AK_日別INOUTﾒﾆｭｰF.INOUT区分
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUTﾒﾆｭｰF.売価 = WK_AK_日別INOUTﾒﾆｭｰF.売価
					AND A_日別INOUTﾒﾆｭｰF.原価 = WK_AK_日別INOUTﾒﾆｭｰF.原価
					)

					IF @@error <> 0 GOTO Error_Proc
			
				END

			--◆◆◆◆◆A_日別INOUT時間別ﾒﾆｭｰF◆◆◆◆◆
			--① A_日別ﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別INOUT時間別ﾒﾆｭｰF
		     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
		    IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別時間別ﾒﾆｭｰF
					INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF
					    SELECT AK_日別INOUT時間別ﾒﾆｭｰF.企業CD, AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, @NewUriDate,INOUT区分, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額, 
							   @UserID, @varSysDate
					      FROM AK_日別INOUT時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別INOUT時間別ﾒﾆｭｰF.企業CD ,AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日,INOUT区分, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別INOUT時間別ﾒﾆｭｰF 更新
					UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 
					A_日別INOUT時間別ﾒﾆｭｰF.O数量 = (A_日別INOUT時間別ﾒﾆｭｰF.O数量 + WK_AK_日別INOUT時間別ﾒﾆｭｰF.O数量),
					A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 + WK_AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 + WK_AK_日別INOUT時間別ﾒﾆｭｰF.O原価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.S数量 = (A_日別INOUT時間別ﾒﾆｭｰF.S数量 + WK_AK_日別INOUT時間別ﾒﾆｭｰF.S数量),
					A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 + WK_AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 + WK_AK_日別INOUT時間別ﾒﾆｭｰF.S原価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_日別INOUT時間別ﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_日別INOUT時間別ﾒﾆｭｰF 
					INNER JOIN 
					(SELECT AK_日別INOUT時間別ﾒﾆｭｰF.企業CD, AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,INOUT区分, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
					      FROM AK_日別INOUT時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別INOUT時間別ﾒﾆｭｰF.企業CD ,AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日,INOUT区分, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別INOUT時間別ﾒﾆｭｰF
					ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売上日
					AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売上時
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売上分
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.売価 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売価
					AND A_日別INOUT時間別ﾒﾆｭｰF.原価 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.原価
					WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate 

					IF @@error <> 0 GOTO Error_Proc

					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF
				    SELECT WK_AK_日別INOUT時間別ﾒﾆｭｰF.企業CD, WK_AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, @NewUriDate, INOUT区分,売上時, 売上分,
				           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, 
						   @UserID, @varSysDate
				    FROM 
					(SELECT AK_日別INOUT時間別ﾒﾆｭｰF.企業CD, AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, INOUT区分,売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
					      FROM AK_日別INOUT時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY AK_日別INOUT時間別ﾒﾆｭｰF.企業CD ,AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, INOUT区分,売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_日別INOUT時間別ﾒﾆｭｰF
				     WHERE WK_AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND WK_AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					AND NOT EXISTS 
					(SELECT * FROM A_日別INOUT時間別ﾒﾆｭｰF 
					WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate
					AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売上時
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売上分
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.売価 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.売価
					AND A_日別INOUT時間別ﾒﾆｭｰF.原価 = WK_AK_日別INOUT時間別ﾒﾆｭｰF.原価
					)			

					IF @@error <> 0 GOTO Error_Proc

				END	
			
			END
		ELSE
		-- ●●●●●売上日更新●●●●●
			BEGIN
				--◆◆◆◆◆A_日別ﾒﾆｭｰF◆◆◆◆◆
				--① A_日別ﾒﾆｭｰF データ存在チェック
			    SELECT @intwCnt = COUNT(*)
			      FROM A_日別ﾒﾆｭｰF
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
			    IF @@error <> 0 GOTO Error_Proc
				
				IF @intwCnt = 0
					BEGIN
					--② 日別ﾒﾆｭｰF 登録
						INSERT INTO A_日別ﾒﾆｭｰF
						    SELECT A_日別ﾒﾆｭｰF.企業CD, A_日別ﾒﾆｭｰF.店舗CD, @NewUriDate,
						           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額, @UserID, @varSysDate
						      FROM A_日別ﾒﾆｭｰF
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @NewUriDate
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
						     GROUP BY A_日別ﾒﾆｭｰF.企業CD ,A_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価

							IF @@error <> 0 GOTO Error_Proc
					END
				ELSE
					BEGIN

						--③-1 A_日別ﾒﾆｭｰF 更新
						UPDATE A_日別ﾒﾆｭｰF SET 
						A_日別ﾒﾆｭｰF.数量 = (A_日別ﾒﾆｭｰF.数量 + WK_A_日別ﾒﾆｭｰF.数量),
						A_日別ﾒﾆｭｰF.売価金額 = (A_日別ﾒﾆｭｰF.売価金額 + WK_A_日別ﾒﾆｭｰF.売価金額),
						A_日別ﾒﾆｭｰF.原価金額 = (A_日別ﾒﾆｭｰF.原価金額 + WK_A_日別ﾒﾆｭｰF.原価金額),
						A_日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
						A_日別ﾒﾆｭｰF.更新日付 = @varSysDate
						FROM A_日別ﾒﾆｭｰF 
						INNER JOIN 
						(
						    SELECT A_日別ﾒﾆｭｰF.企業CD, A_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
						           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
						      FROM A_日別ﾒﾆｭｰF
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @NewUriDate
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
						     GROUP BY A_日別ﾒﾆｭｰF.企業CD ,A_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
						) AS WK_A_日別ﾒﾆｭｰF
						ON A_日別ﾒﾆｭｰF.企業CD = WK_A_日別ﾒﾆｭｰF.企業CD
						AND A_日別ﾒﾆｭｰF.店舗CD = WK_A_日別ﾒﾆｭｰF.店舗CD
						AND A_日別ﾒﾆｭｰF.売上日 = WK_A_日別ﾒﾆｭｰF.売上日
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
						AND A_日別ﾒﾆｭｰF.売価 = WK_A_日別ﾒﾆｭｰF.売価
						AND A_日別ﾒﾆｭｰF.原価 = WK_A_日別ﾒﾆｭｰF.原価
						WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate

						IF @@error <> 0 GOTO Error_Proc

						--③-2 反映先データにないデータが存在する場合は登録
						INSERT INTO A_日別ﾒﾆｭｰF
					    SELECT WK_A_日別ﾒﾆｭｰF.企業CD, WK_A_日別ﾒﾆｭｰF.店舗CD, @NewUriDate,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           数量, 売価, 原価, 売価金額, 原価金額, @UserID, @varSysDate
					    FROM 
						(
						    SELECT A_日別ﾒﾆｭｰF.企業CD, A_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
						           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
						      FROM A_日別ﾒﾆｭｰF
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @NewUriDate
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
						     GROUP BY A_日別ﾒﾆｭｰF.企業CD ,A_日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
						) AS WK_A_日別ﾒﾆｭｰF
					     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd
						AND NOT EXISTS 
						(SELECT * FROM A_日別ﾒﾆｭｰF 
						WHERE A_日別ﾒﾆｭｰF.企業CD = WK_A_日別ﾒﾆｭｰF.企業CD 
						AND A_日別ﾒﾆｭｰF.店舗CD = WK_A_日別ﾒﾆｭｰF.店舗CD 
						AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
						AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
						AND A_日別ﾒﾆｭｰF.売価 = WK_A_日別ﾒﾆｭｰF.売価
						AND A_日別ﾒﾆｭｰF.原価 = WK_A_日別ﾒﾆｭｰF.原価
						)
						IF @@error <> 0 GOTO Error_Proc
					END
					

				--◆◆◆◆◆A_日別時間別ﾒﾆｭｰF◆◆◆◆◆
				--① A_日別ﾒﾆｭｰF データ存在チェック
			    SELECT @intwCnt = COUNT(*)
			      FROM A_日別時間別ﾒﾆｭｰF
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
			    IF @@error <> 0 GOTO Error_Proc
				
				IF @intwCnt = 0
					BEGIN
						--② 日別時間別ﾒﾆｭｰF
						INSERT INTO A_日別時間別ﾒﾆｭｰF
						    SELECT A_日別時間別ﾒﾆｭｰF.企業CD, A_日別時間別ﾒﾆｭｰF.店舗CD, @NewUriDate, 売上時, 売上分,
						           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額, 
								   @UserID, @varSysDate
						      FROM A_日別時間別ﾒﾆｭｰF
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @NewUriDate
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
						     GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD ,A_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
						
						IF @@error <> 0 GOTO Error_Proc
					END
				ELSE
					BEGIN
						--③-1 A_日別時間別ﾒﾆｭｰF 更新
						UPDATE A_日別時間別ﾒﾆｭｰF SET 
						A_日別時間別ﾒﾆｭｰF.O数量 = (A_日別時間別ﾒﾆｭｰF.O数量 + WK_A_日別時間別ﾒﾆｭｰF.O数量),
						A_日別時間別ﾒﾆｭｰF.O売価金額 = (A_日別時間別ﾒﾆｭｰF.O売価金額 + WK_A_日別時間別ﾒﾆｭｰF.O売価金額),
						A_日別時間別ﾒﾆｭｰF.O原価金額 = (A_日別時間別ﾒﾆｭｰF.O原価金額 + WK_A_日別時間別ﾒﾆｭｰF.O原価金額),
						A_日別時間別ﾒﾆｭｰF.S数量 = (A_日別時間別ﾒﾆｭｰF.S数量 + WK_A_日別時間別ﾒﾆｭｰF.S数量),
						A_日別時間別ﾒﾆｭｰF.S売価金額 = (A_日別時間別ﾒﾆｭｰF.S売価金額 + WK_A_日別時間別ﾒﾆｭｰF.S売価金額),
						A_日別時間別ﾒﾆｭｰF.S原価金額 = (A_日別時間別ﾒﾆｭｰF.S原価金額 + WK_A_日別時間別ﾒﾆｭｰF.S原価金額),
						A_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
						A_日別時間別ﾒﾆｭｰF.更新日付 = @varSysDate
						FROM A_日別時間別ﾒﾆｭｰF 
						INNER JOIN 
						(SELECT A_日別時間別ﾒﾆｭｰF.企業CD, A_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, 売上時, 売上分,
						           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
						      FROM A_日別時間別ﾒﾆｭｰF
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @NewUriDate
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
						     GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD ,A_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
						) AS WK_A_日別時間別ﾒﾆｭｰF
						ON A_日別時間別ﾒﾆｭｰF.企業CD = WK_A_日別時間別ﾒﾆｭｰF.企業CD
						AND A_日別時間別ﾒﾆｭｰF.店舗CD = WK_A_日別時間別ﾒﾆｭｰF.店舗CD
						AND A_日別時間別ﾒﾆｭｰF.売上日 = WK_A_日別時間別ﾒﾆｭｰF.売上日
						AND A_日別時間別ﾒﾆｭｰF.売上時 = WK_A_日別時間別ﾒﾆｭｰF.売上時
						AND A_日別時間別ﾒﾆｭｰF.売上分 = WK_A_日別時間別ﾒﾆｭｰF.売上分
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
						AND A_日別時間別ﾒﾆｭｰF.売価 = WK_A_日別時間別ﾒﾆｭｰF.売価
						AND A_日別時間別ﾒﾆｭｰF.原価 = WK_A_日別時間別ﾒﾆｭｰF.原価
						WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate 

						IF @@error <> 0 GOTO Error_Proc

						--③-2 反映先データにないデータが存在する場合は登録
						INSERT INTO A_日別時間別ﾒﾆｭｰF
					    SELECT WK_A_日別時間別ﾒﾆｭｰF.企業CD, WK_A_日別時間別ﾒﾆｭｰF.店舗CD, @NewUriDate, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, 
							   @UserID, @varSysDate
					    FROM 
						(SELECT A_日別時間別ﾒﾆｭｰF.企業CD, A_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, 売上時, 売上分,
						           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
						           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
						      FROM A_日別時間別ﾒﾆｭｰF
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @NewUriDate
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
						     GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD ,A_日別時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
						) AS WK_A_日別時間別ﾒﾆｭｰF
					     WHERE WK_A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND WK_A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd 
						AND NOT EXISTS 
						(SELECT * FROM A_日別時間別ﾒﾆｭｰF 
						WHERE A_日別時間別ﾒﾆｭｰF.企業CD = WK_A_日別時間別ﾒﾆｭｰF.企業CD
						AND A_日別時間別ﾒﾆｭｰF.店舗CD = WK_A_日別時間別ﾒﾆｭｰF.店舗CD
						AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate
						AND A_日別時間別ﾒﾆｭｰF.売上時 = WK_A_日別時間別ﾒﾆｭｰF.売上時
						AND A_日別時間別ﾒﾆｭｰF.売上分 = WK_A_日別時間別ﾒﾆｭｰF.売上分
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
						AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
						AND A_日別時間別ﾒﾆｭｰF.売価 = WK_A_日別時間別ﾒﾆｭｰF.売価
						AND A_日別時間別ﾒﾆｭｰF.原価 = WK_A_日別時間別ﾒﾆｭｰF.原価
						)			

						IF @@error <> 0 GOTO Error_Proc

					END	

				--◆◆◆◆◆A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
				--① A_日別ﾒﾆｭｰﾌﾘｰ集計F データ存在チェック
				SELECT @intwCnt = COUNT(*)
				FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
				WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
				IF @@error <> 0 GOTO Error_Proc
				
				IF @intwCnt = 0
					BEGIN
					--② 日別ﾒﾆｭｰﾌﾘｰ集計F 登録
						INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F(
							企業CD, 店舗CD, 売上日,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量, 売価, 原価, 売価金額, 原価金額,
							ﾕｰｻﾞID, 更新日付
						)
						SELECT 
							WK_SUM.企業CD, WK_SUM.店舗CD, @NewUriDate,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
							WK_SUM.ﾌﾘｰ1集計CD, WK_SUM.ﾌﾘｰ2集計CD, WK_SUM.ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
							VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
							VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
							数量, 売価, 原価, 売価金額, 原価金額,
							@UserID, @varSysDate
						FROM (
							SELECT 
								SESSIONID, 作成日時,
								A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
								ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
								SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
							FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
								INNER JOIN WAK_履歴F
								        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
								       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
								       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
								       AND WAK_履歴F.新売上日 = @NewUriDate
								       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								       AND WAK_履歴F.SESSIONID = @WkSessionId  
								       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
							  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
							GROUP BY 
								WAK_履歴F.SESSIONID,
								WAK_履歴F.作成日時,
								WAK_履歴F.新売上日,
								A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
								A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
								ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, 
								ﾒﾆｭｰ名称, 売価, 原価
						) WK_SUM
						INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
						   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
						  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD

						IF @@error <> 0 GOTO Error_Proc
					END
				ELSE
					BEGIN
						--③-1 A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新
						UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET 
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 = 
								CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
								     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称
								     ELSE WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 
								     END,
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 = 
								CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
								     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称
								     ELSE WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 
								     END,
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称 = 
								CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
								     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
								     ELSE WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
								     END,
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 + WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量),
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 + WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額),
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 + WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額),
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID = @UserID,
							A_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付 = @varSysDate
						FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
							INNER JOIN (
								SELECT 
									WK_SUM.企業CD, WK_SUM.店舗CD, WK_SUM.売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
									WK_SUM.ﾌﾘｰ1集計CD, WK_SUM.ﾌﾘｰ2集計CD, WK_SUM.ﾌﾘｰ3集計CD,
									VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.旧売上日,
									VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
									VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
									VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									数量, 売価, 原価, 売価金額, 原価金額
								FROM (
									SELECT 
										SESSIONID, 作成日時,
										A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
										ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
										ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
										ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
										SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
									FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
										INNER JOIN WAK_履歴F
										        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
										       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
										       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
										       AND WAK_履歴F.新売上日 = @NewUriDate
										       AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
										       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
										       AND WAK_履歴F.SESSIONID = @WkSessionId
										       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
									  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
									GROUP BY 
										WAK_履歴F.SESSIONID,
										WAK_履歴F.作成日時,
										WAK_履歴F.新売上日,
										A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
										A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
										ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
										ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
										ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 
										売価, 原価
								) AS WK_SUM
								INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
								   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
							) AS WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F
							  ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価
							 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価
						WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
						  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd 
						  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate

						IF @@error <> 0 GOTO Error_Proc

						--③-2 反映先データにないデータが存在する場合は登録
						INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F(
							企業CD, 店舗CD, 売上日,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量, 売価, 原価, 売価金額, 原価金額,
							ﾕｰｻﾞID, 更新日付
						)
						SELECT 
							WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, @NewUriDate,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量, 売価, 原価, 売価金額, 原価金額, @UserID, @varSysDate
						FROM (
							SELECT 
								WK_SUM.企業CD, WK_SUM.店舗CD, WK_SUM.売上日,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
								WK_SUM.ﾌﾘｰ1集計CD, WK_SUM.ﾌﾘｰ2集計CD, WK_SUM.ﾌﾘｰ3集計CD,
								VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
								VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
								VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
								ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
								数量, 売価, 原価, 売価金額, 原価金額
							FROM (
								SELECT 
									SESSIONID, 作成日時,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
								FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
									INNER JOIN WAK_履歴F
									        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
									       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
									       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
									       AND WAK_履歴F.新売上日 = @NewUriDate
									       AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
									       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
									       AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
								GROUP BY 
									WAK_履歴F.SESSIONID,
									WAK_履歴F.作成日時,
									WAK_履歴F.新売上日,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, 
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 
									売価, 原価
							) AS WK_SUM
								INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
								   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
								  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
						) AS WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F
						WHERE 企業CD = @KigyoCd 
							AND 店舗CD = @TenpoCd
							AND NOT EXISTS (
								SELECT * FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
								WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価
							)
							
						IF @@error <> 0 GOTO Error_Proc

					END
					
			
			--◆◆◆◆◆A_日別INOUTﾒﾆｭｰF◆◆◆◆◆
			--① A_日別INOUTﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別INOUTﾒﾆｭｰF
		     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
		    IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別ﾒﾆｭｰF 登録
					INSERT INTO A_日別INOUTﾒﾆｭｰF
					    SELECT A_日別INOUTﾒﾆｭｰF.企業CD, A_日別INOUTﾒﾆｭｰF.店舗CD, @NewUriDate,
					           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額, @UserID, @varSysDate
					      FROM A_日別INOUTﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY A_日別INOUTﾒﾆｭｰF.企業CD ,A_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別INOUTﾒﾆｭｰF 更新
					UPDATE A_日別INOUTﾒﾆｭｰF SET 
					A_日別INOUTﾒﾆｭｰF.数量 = (A_日別INOUTﾒﾆｭｰF.数量 + WK_A_日別INOUTﾒﾆｭｰF.数量),
					A_日別INOUTﾒﾆｭｰF.売価金額 = (A_日別INOUTﾒﾆｭｰF.売価金額 + WK_A_日別INOUTﾒﾆｭｰF.売価金額),
					A_日別INOUTﾒﾆｭｰF.原価金額 = (A_日別INOUTﾒﾆｭｰF.原価金額 + WK_A_日別INOUTﾒﾆｭｰF.原価金額),
					A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_日別INOUTﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_日別INOUTﾒﾆｭｰF 
					INNER JOIN 
					(
					    SELECT A_日別INOUTﾒﾆｭｰF.企業CD, A_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM A_日別INOUTﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY A_日別INOUTﾒﾆｭｰF.企業CD ,A_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_A_日別INOUTﾒﾆｭｰF
					ON A_日別INOUTﾒﾆｭｰF.企業CD = WK_A_日別INOUTﾒﾆｭｰF.企業CD
					AND A_日別INOUTﾒﾆｭｰF.店舗CD = WK_A_日別INOUTﾒﾆｭｰF.店舗CD
					AND A_日別INOUTﾒﾆｭｰF.売上日 = WK_A_日別INOUTﾒﾆｭｰF.売上日
					AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WK_A_日別INOUTﾒﾆｭｰF.INOUT区分
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUTﾒﾆｭｰF.売価 = WK_A_日別INOUTﾒﾆｭｰF.売価
					AND A_日別INOUTﾒﾆｭｰF.原価 = WK_A_日別INOUTﾒﾆｭｰF.原価
					WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate

					IF @@error <> 0 GOTO Error_Proc

					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別INOUTﾒﾆｭｰF
				    SELECT WK_A_日別INOUTﾒﾆｭｰF.企業CD, WK_A_日別INOUTﾒﾆｭｰF.店舗CD, @NewUriDate,
				           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           数量, 売価, 原価, 売価金額, 原価金額, @UserID, @varSysDate
				    FROM 
					(
					    SELECT A_日別INOUTﾒﾆｭｰF.企業CD, A_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM A_日別INOUTﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY A_日別INOUTﾒﾆｭｰF.企業CD ,A_日別INOUTﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 ,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_A_日別INOUTﾒﾆｭｰF
				     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd
					AND NOT EXISTS 
					(SELECT * FROM A_日別INOUTﾒﾆｭｰF 
					WHERE A_日別INOUTﾒﾆｭｰF.企業CD = WK_A_日別INOUTﾒﾆｭｰF.企業CD 
					AND A_日別INOUTﾒﾆｭｰF.店舗CD = WK_A_日別INOUTﾒﾆｭｰF.店舗CD 
					AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate
					AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WK_A_日別INOUTﾒﾆｭｰF.INOUT区分
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUTﾒﾆｭｰF.売価 = WK_A_日別INOUTﾒﾆｭｰF.売価
					AND A_日別INOUTﾒﾆｭｰF.原価 = WK_A_日別INOUTﾒﾆｭｰF.原価
					)

					IF @@error <> 0 GOTO Error_Proc
			
				END

			--◆◆◆◆◆A_日別INOUT時間別ﾒﾆｭｰF◆◆◆◆◆
			--① A_日別ﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別INOUT時間別ﾒﾆｭｰF
		     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
		    IF @@error <> 0 GOTO Error_Proc
			
			IF @intwCnt = 0
				BEGIN
					--② 日別時間別ﾒﾆｭｰF
					INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF
					    SELECT A_日別INOUT時間別ﾒﾆｭｰF.企業CD, A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, @NewUriDate,INOUT区分, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額, 
							   @UserID, @varSysDate
					      FROM A_日別INOUT時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY A_日別INOUT時間別ﾒﾆｭｰF.企業CD ,A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日,INOUT区分, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					--③-1 A_日別INOUT時間別ﾒﾆｭｰF 更新
					UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 
					A_日別INOUT時間別ﾒﾆｭｰF.O数量 = (A_日別INOUT時間別ﾒﾆｭｰF.O数量 + WK_A_日別INOUT時間別ﾒﾆｭｰF.O数量),
					A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 + WK_A_日別INOUT時間別ﾒﾆｭｰF.O売価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 + WK_A_日別INOUT時間別ﾒﾆｭｰF.O原価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.S数量 = (A_日別INOUT時間別ﾒﾆｭｰF.S数量 + WK_A_日別INOUT時間別ﾒﾆｭｰF.S数量),
					A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 + WK_A_日別INOUT時間別ﾒﾆｭｰF.S売価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 + WK_A_日別INOUT時間別ﾒﾆｭｰF.S原価金額),
					A_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_日別INOUT時間別ﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_日別INOUT時間別ﾒﾆｭｰF 
					INNER JOIN 
					(SELECT A_日別INOUT時間別ﾒﾆｭｰF.企業CD, A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日,INOUT区分, 売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
					      FROM A_日別INOUT時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY A_日別INOUT時間別ﾒﾆｭｰF.企業CD ,A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日,INOUT区分, 売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_A_日別INOUT時間別ﾒﾆｭｰF
					ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WK_A_日別INOUT時間別ﾒﾆｭｰF.企業CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WK_A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売上日
					AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WK_A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売上時
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売上分
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.売価 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売価
					AND A_日別INOUT時間別ﾒﾆｭｰF.原価 = WK_A_日別INOUT時間別ﾒﾆｭｰF.原価
					WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate 

					IF @@error <> 0 GOTO Error_Proc

					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF
				    SELECT WK_A_日別INOUT時間別ﾒﾆｭｰF.企業CD, WK_A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, @NewUriDate, INOUT区分,売上時, 売上分,
				           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, 
						   @UserID, @varSysDate
				    FROM 
					(SELECT A_日別INOUT時間別ﾒﾆｭｰF.企業CD, A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, INOUT区分,売上時, 売上分,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           売価, 原価, SUM(O数量) AS O数量, SUM(O売価金額) AS O売価金額, SUM(O原価金額) AS O原価金額, SUM(S数量) AS S数量, SUM(S売価金額) AS S売価金額, SUM(S原価金額) AS S原価金額
					      FROM A_日別INOUT時間別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @NewUriDate
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					     GROUP BY A_日別INOUT時間別ﾒﾆｭｰF.企業CD ,A_日別INOUT時間別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, INOUT区分,売上時, 売上分 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_A_日別INOUT時間別ﾒﾆｭｰF
				     WHERE WK_A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND WK_A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					AND NOT EXISTS 
					(SELECT * FROM A_日別INOUT時間別ﾒﾆｭｰF 
					WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WK_A_日別INOUT時間別ﾒﾆｭｰF.企業CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WK_A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate
					AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WK_A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売上時
					AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売上分
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_日別INOUT時間別ﾒﾆｭｰF.売価 = WK_A_日別INOUT時間別ﾒﾆｭｰF.売価
					AND A_日別INOUT時間別ﾒﾆｭｰF.原価 = WK_A_日別INOUT時間別ﾒﾆｭｰF.原価
					)			

					IF @@error <> 0 GOTO Error_Proc

				END	
			END
		END
	ELSE
	--●●●●●●●●●●●●●●●●●●●●
	--●●●●●ﾒﾆｭｰ付替有 ｻｰﾊﾞｰ優先●●●●●
	--●●●●●●●●●●●●●●●●●●●●
	
		BEGIN
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @TenpoCd
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @NewUriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @NewUriDate

			IF @UpdFlg = 0 
			-- 営業日確定
				BEGIN
				
				/*■■■■■ﾒﾆｭｰﾏｽﾀより設定■■■■■*/
				IF  @numChkData IS NULL 
					BEGIN
					
						--◆◆◆◆◆A_日別ﾒﾆｭｰF◆◆◆◆◆
						--① A_日別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰF 
						WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
									(SELECT 
					                  	 AK_日別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
					                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別ﾒﾆｭｰF.数量) AS 数量,
										 SUM(AK_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
										 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END  AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価  END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別ﾒﾆｭｰF
										 	ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
										    AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
										INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY AK_日別ﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 WAK_履歴F.新売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												  ELSE M_ﾒﾆｭｰ.新売価 END ,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END 
										   ) AS M_MENU 	
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU


								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰF 更新
								UPDATE A_日別ﾒﾆｭｰF SET 
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別ﾒﾆｭｰF.売価 = WWK_AK_日別ﾒﾆｭｰF.売価,
								A_日別ﾒﾆｭｰF.原価 = WWK_AK_日別ﾒﾆｭｰF.原価,
								A_日別ﾒﾆｭｰF.数量 = (A_日別ﾒﾆｭｰF.数量 + WWK_AK_日別ﾒﾆｭｰF.数量),
								A_日別ﾒﾆｭｰF.売価金額 = (A_日別ﾒﾆｭｰF.売価金額 + WWK_AK_日別ﾒﾆｭｰF.売価金額),
								A_日別ﾒﾆｭｰF.原価金額 = (A_日別ﾒﾆｭｰF.原価金額 + WWK_AK_日別ﾒﾆｭｰF.原価金額),
								A_日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額 
						           	 FROM 
									(SELECT 
					                  	 AK_日別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
					                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別ﾒﾆｭｰF.数量) AS 数量,
										 SUM(AK_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
										 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END  AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END  AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別ﾒﾆｭｰF
										 	ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
										    AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
										INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY AK_日別ﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 WAK_履歴F.新売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												  ELSE M_ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END
										   ) AS M_MENU 	
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								) AS WWK_AK_日別ﾒﾆｭｰF
								ON A_日別ﾒﾆｭｰF.企業CD = WWK_AK_日別ﾒﾆｭｰF.企業CD
								AND A_日別ﾒﾆｭｰF.店舗CD = WWK_AK_日別ﾒﾆｭｰF.店舗CD
								AND A_日別ﾒﾆｭｰF.売上日 = WWK_AK_日別ﾒﾆｭｰF.売上日
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
					
								IF @@error <> 0 GOTO Error_Proc
					
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 								
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
									(SELECT 
					                  	 AK_日別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
					                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別ﾒﾆｭｰF.数量) AS 数量,
										 SUM(AK_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
										 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別ﾒﾆｭｰF
										 	ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
										    AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
										INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY AK_日別ﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 WAK_履歴F.新売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												  ELSE M_ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END
										   ) AS M_MENU 	
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別ﾒﾆｭｰF 
								WHERE A_日別ﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別ﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別ﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc

							END
							
					--◆◆◆◆◆A_日別時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
						BEGIN					
							--② 日別時間別ﾒﾆｭｰF 登録処理
							INSERT INTO A_日別時間別ﾒﾆｭｰF (
									企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
								    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
							SELECT  企業CD,店舗CD,@NewUriDate,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
									S数量,S売価金額,S数量*原価,@UserID, @varSysDate
							FROM 
							(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
						           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
									CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
									CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
									CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									O数量,O売価金額,S数量,S売価金額
					           	 FROM 
						           	(SELECT 
				                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日 AS 売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 SUM(AK_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
									 SUM(AK_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
									 SUM(AK_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
									 SUM(AK_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
									 FROM M_店舗 
									 LEFT JOIN AK_日別時間別ﾒﾆｭｰF
								        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
									 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
									GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END				                   	 
				  					   ) AS M_MENU 
						         LEFT JOIN M_ﾒﾆｭｰ部門 
						            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
						           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
						           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
						         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
						            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
						           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
						           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
						         WHERE M_MENU.企業CD = @KigyoCd  
						           AND M_MENU.店舗CD = @TenpoCd) AS MENU

							IF @@error <> 0 GOTO Error_Proc
						END
						ELSE
						BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別時間別ﾒﾆｭｰF SET 
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別時間別ﾒﾆｭｰF.売価 = WWK_AK_日別時間別ﾒﾆｭｰF.売価,
								A_日別時間別ﾒﾆｭｰF.原価 = WWK_AK_日別時間別ﾒﾆｭｰF.原価,
								A_日別時間別ﾒﾆｭｰF.O数量 = (A_日別時間別ﾒﾆｭｰF.O数量 + WWK_AK_日別時間別ﾒﾆｭｰF.O数量),
								A_日別時間別ﾒﾆｭｰF.O売価金額 = (A_日別時間別ﾒﾆｭｰF.O売価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.O売価金額),
								A_日別時間別ﾒﾆｭｰF.O原価金額 = (A_日別時間別ﾒﾆｭｰF.O原価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.O原価金額),
								A_日別時間別ﾒﾆｭｰF.S数量 = (A_日別時間別ﾒﾆｭｰF.S数量 + WWK_AK_日別時間別ﾒﾆｭｰF.S数量),
								A_日別時間別ﾒﾆｭｰF.S売価金額 = (A_日別時間別ﾒﾆｭｰF.S売価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.S売価金額),
								A_日別時間別ﾒﾆｭｰF.S原価金額 = (A_日別時間別ﾒﾆｭｰF.S原価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.S原価金額),
								A_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
				                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日 AS 売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 SUM(AK_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
									 SUM(AK_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
									 SUM(AK_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
									 SUM(AK_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
									 FROM M_店舗 
									 LEFT JOIN AK_日別時間別ﾒﾆｭｰF
								        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
									 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
									GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END
				  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_AK_日別時間別ﾒﾆｭｰF
									ON A_日別時間別ﾒﾆｭｰF.企業CD = WWK_AK_日別時間別ﾒﾆｭｰF.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = WWK_AK_日別時間別ﾒﾆｭｰF.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = WWK_AK_日別時間別ﾒﾆｭｰF.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = WWK_AK_日別時間別ﾒﾆｭｰF.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = WWK_AK_日別時間別ﾒﾆｭｰF.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
						
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別時間別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
									    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
				                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日 AS 売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 SUM(AK_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
									 SUM(AK_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
									 SUM(AK_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
									 SUM(AK_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
									 FROM M_店舗 
									 LEFT JOIN AK_日別時間別ﾒﾆｭｰF
								        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
									 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
									GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END
				  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別時間別ﾒﾆｭｰF 
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			
								IF @@error <> 0 GOTO Error_Proc
									
						END

						--◆◆◆◆◆A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
						--① A_日別ﾒﾆｭｰﾌﾘｰ集計F データ存在チェック
						SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
						WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
						
						IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰﾌﾘｰ集計F 登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額, 
									ﾕｰｻﾞID, 更新日付
								) 
								SELECT  
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT 
										M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD, 
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.業態CD,
											WK_SUM.店舗CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												WAK_履歴F.新売上日 AS 売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END  AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												    WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												    ELSE M_ﾒﾆｭｰ.新原価  END AS GENKA
											FROM M_店舗 
												INNER JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId
												       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_ﾒﾆｭｰ
												       ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
												      AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
												      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
											  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END ,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END 
										) WK_SUM
										INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
										   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU
										LEFT JOIN M_ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
										      AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
										AND M_MENU.店舗CD = @TenpoCd
								) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新
								UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F 
								SET 
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称
										     ELSE WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称
										     ELSE WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     ELSE WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 + WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 + WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 + WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID = @UserID,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
									INNER JOIN (
										SELECT  
											企業CD, 店舗CD, @NewUriDate AS 売上日,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
											ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
											数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
											旧売上日, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称
										FROM (
											SELECT 
												M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,
												M_MENU.ﾒﾆｭｰCD, 
												M_MENU.ﾌﾘｰ1集計CD,
												M_MENU.ﾌﾘｰ2集計CD,
												M_MENU.ﾌﾘｰ3集計CD,
												M_MENU.旧売上日,
												M_MENU.ﾌﾘｰ1集計名称,
												M_MENU.ﾌﾘｰ2集計名称,
												M_MENU.ﾌﾘｰ3集計名称,
												CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
												CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
												CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
												CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
												CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
												CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
												CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
												数量,売価金額
											FROM (
												SELECT 
													WK_SUM.企業CD,
													WK_SUM.業態CD,
													WK_SUM.店舗CD,
													WK_SUM.売上日,
													WK_SUM.ﾒﾆｭｰCD,
													WK_SUM.ﾌﾘｰ1集計CD,
													WK_SUM.ﾌﾘｰ2集計CD,
													WK_SUM.ﾌﾘｰ3集計CD,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.旧売上日,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
													WK_SUM.数量,
													WK_SUM.売価金額,
													WK_SUM.BUMON_CD,
													WK_SUM.MENU_NM,
													WK_SUM.BAIKA,
													WK_SUM.GENKA
												FROM (
													SELECT 
														SESSIONID, 作成日時,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														M_店舗.業態CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														WAK_履歴F.新売上日 AS 売上日,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
														SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
														     ELSE M_ﾒﾆｭｰ.新売価 END  AS BAIKA,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
														     ELSE M_ﾒﾆｭｰ.新原価 END  AS GENKA
													FROM M_店舗 
														INNER JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F
														        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														INNER JOIN WAK_履歴F
														        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
														       AND WAK_履歴F.新売上日 = @NewUriDate
														       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														       AND WAK_履歴F.SESSIONID = @WkSessionId
														       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
														LEFT JOIN M_ﾒﾆｭｰ
														       ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
														      AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
							  						      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
													WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
													  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
													GROUP BY 
														WAK_履歴F.SESSIONID,
														WAK_履歴F.作成日時,
														WAK_履歴F.新売上日,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														M_店舗.業態CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
														     ELSE M_ﾒﾆｭｰ.新売価 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
														     ELSE M_ﾒﾆｭｰ.新原価 END
												) WK_SUM
												INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
												   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
											) AS M_MENU 
												LEFT JOIN M_ﾒﾆｭｰ部門 
												       ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
												      AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
												      AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
												LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
												       ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
												      AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
												      AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
											WHERE M_MENU.企業CD = @KigyoCd  
											  AND M_MENU.店舗CD = @TenpoCd
										) AS MENU
									) AS WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F
										  ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
										 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
										 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
										 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
										 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
										 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
										 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
								WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
					
								IF @@error <> 0 GOTO Error_Proc

								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額,
									ﾕｰｻﾞID, 更新日付
								)
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD, 
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量, 売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.業態CD,
											WK_SUM.店舗CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												WAK_履歴F.新売上日 AS 売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId
												       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_ﾒﾆｭｰ
												       ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
												      AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
							  				      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
											  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END
										) AS WK_SUM
											INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
											   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
											  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU 
										LEFT JOIN M_ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
										      AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU
								WHERE 
									NOT EXISTS (
										SELECT * FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
										WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = MENU.企業CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = MENU.店舗CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = MENU.売上日 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = MENU.ﾌﾘｰ1集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = MENU.ﾌﾘｰ2集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = MENU.ﾌﾘｰ3集計CD
									)

								IF @@error <> 0 GOTO Error_Proc

							END

						--◆◆◆◆◆A_日別INOUTﾒﾆｭｰF◆◆◆◆◆
						--① A_日別INOUTﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUTﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
										企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 AK_日別INOUTﾒﾆｭｰF.売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(AK_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(AK_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN AK_日別INOUTﾒﾆｭｰF
											        ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_ﾒﾆｭｰ
												    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
												   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
							  					   AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											     WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
											     GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD ,
								                   	 M_店舗.業態CD,
													 AK_日別INOUTﾒﾆｭｰF.店舗CD,
													 AK_日別INOUTﾒﾆｭｰF.売上日,
													 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
								                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
														  ELSE M_ﾒﾆｭｰ.新売価 END,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
														  ELSE M_ﾒﾆｭｰ.新原価 END
							  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別INOUTﾒﾆｭｰF 更新
								UPDATE A_日別INOUTﾒﾆｭｰF SET 
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUTﾒﾆｭｰF.売価 = WWK_AK_日別INOUTﾒﾆｭｰF.売価,
								A_日別INOUTﾒﾆｭｰF.原価 = WWK_AK_日別INOUTﾒﾆｭｰF.原価,
								A_日別INOUTﾒﾆｭｰF.数量 = (A_日別INOUTﾒﾆｭｰF.数量 + WWK_AK_日別INOUTﾒﾆｭｰF.数量),
								A_日別INOUTﾒﾆｭｰF.売価金額 = (A_日別INOUTﾒﾆｭｰF.売価金額 + WWK_AK_日別INOUTﾒﾆｭｰF.売価金額),
								A_日別INOUTﾒﾆｭｰF.原価金額 = (A_日別INOUTﾒﾆｭｰF.原価金額 + WWK_AK_日別INOUTﾒﾆｭｰF.原価金額),
								A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUTﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUTﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 AK_日別INOUTﾒﾆｭｰF.売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(AK_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(AK_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN AK_日別INOUTﾒﾆｭｰF
										         ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
											    AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
												INNER JOIN WAK_履歴F
												ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
												AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
												AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
												AND WAK_履歴F.新売上日 = @NewUriDate
												AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											    AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					    AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD												 
											    WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
												GROUP BY 
							                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 AK_日別INOUTﾒﾆｭｰF.売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END
												 ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								) AS WWK_AK_日別INOUTﾒﾆｭｰF
								ON A_日別INOUTﾒﾆｭｰF.企業CD = WWK_AK_日別INOUTﾒﾆｭｰF.企業CD
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = WWK_AK_日別INOUTﾒﾆｭｰF.店舗CD
								AND A_日別INOUTﾒﾆｭｰF.売上日 = WWK_AK_日別INOUTﾒﾆｭｰF.売上日
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WWK_AK_日別INOUTﾒﾆｭｰF.INOUT区分
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate
					
								IF @@error <> 0 GOTO Error_Proc
					
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
										企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 								
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 AK_日別INOUTﾒﾆｭｰF.売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(AK_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(AK_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN AK_日別INOUTﾒﾆｭｰF
								        		 ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
									  			 AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
												 ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
												 AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
												 AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
												 AND WAK_履歴F.新売上日 = @NewUriDate
												 AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												 AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_ﾒﾆｭｰ
											     ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											     AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					     AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											     WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
							                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 AK_日別INOUTﾒﾆｭｰF.売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END
						  					     ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別INOUTﾒﾆｭｰF 
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別INOUTﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分 
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc

							END
							
					--◆◆◆◆◆A_日別INOUT時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別INOUT時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUT時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
						BEGIN					
							--② 日別時間別ﾒﾆｭｰF 登録処理
							INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
									企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
								    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
							SELECT  企業CD,店舗CD,@NewUriDate,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
									S数量,S売価金額,S数量*原価,@UserID, @varSysDate
							FROM 
							(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
						           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
									CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
									CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
									CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									O数量,O売価金額,S数量,S売価金額
					           	 FROM 
					           	(SELECT 
					                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_ﾒﾆｭｰ
										    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
										   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
					  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
										AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日,
										 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
						         LEFT JOIN M_ﾒﾆｭｰ部門 
						            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
						           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
						           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
						         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
						            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
						           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
						           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
						         WHERE M_MENU.企業CD = @KigyoCd  
						           AND M_MENU.店舗CD = @TenpoCd) AS MENU

							IF @@error <> 0 GOTO Error_Proc
						END
						ELSE
						BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.売価 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売価,
								A_日別INOUT時間別ﾒﾆｭｰF.原価 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.原価,
								A_日別INOUT時間別ﾒﾆｭｰF.O数量 = (A_日別INOUT時間別ﾒﾆｭｰF.O数量 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.O数量),
								A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.O原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S数量 = (A_日別INOUT時間別ﾒﾆｭｰF.S数量 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.S数量),
								A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.S原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUT時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUT時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
					           	(SELECT 
					                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_ﾒﾆｭｰ
										    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
										   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
					  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
										AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日,
										 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_AK_日別INOUT時間別ﾒﾆｭｰF
									ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
						
								IF @@error <> 0 GOTO Error_Proc

								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
									    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
					           	(SELECT 
					                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_ﾒﾆｭｰ
										    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
										   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
					  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
										AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日,
										 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別INOUT時間別ﾒﾆｭｰF 
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			
									
								IF @@error <> 0 GOTO Error_Proc
								
						END
							
					END
					
				ELSE
				/*■■■■■店舗ﾒﾆｭｰﾏｽﾀより設定■■■■■*/
					BEGIN
					

						--◆◆◆◆◆A_日別ﾒﾆｭｰF◆◆◆◆◆
						--① A_日別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN

								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 AK_日別ﾒﾆｭｰF.企業CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日 AS 売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(AK_日別ﾒﾆｭｰF.数量) AS 数量,
												 SUM(AK_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN AK_日別ﾒﾆｭｰF
											        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
														ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
														AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
														AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
														AND WAK_履歴F.新売上日 = @NewUriDate
														AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_店舗ﾒﾆｭｰ
												    ON AK_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												   AND AK_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
							  					 WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
												 GROUP BY AK_日別ﾒﾆｭｰF.企業CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰF 更新
								UPDATE A_日別ﾒﾆｭｰF SET 
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別ﾒﾆｭｰF.売価 = WWK_AK_日別ﾒﾆｭｰF.売価,
								A_日別ﾒﾆｭｰF.原価 = WWK_AK_日別ﾒﾆｭｰF.原価,
								A_日別ﾒﾆｭｰF.数量 = (A_日別ﾒﾆｭｰF.数量 + WWK_AK_日別ﾒﾆｭｰF.数量),
								A_日別ﾒﾆｭｰF.売価金額 = (A_日別ﾒﾆｭｰF.売価金額 + WWK_AK_日別ﾒﾆｭｰF.売価金額),
								A_日別ﾒﾆｭｰF.原価金額 = (A_日別ﾒﾆｭｰF.原価金額 + WWK_AK_日別ﾒﾆｭｰF.原価金額),
								A_日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰF 
								INNER JOIN (
									SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
												数量,売価,原価,売価金額,原価*数量 AS 原価金額
									FROM 
									(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
								           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
											CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
											CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
											CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
											CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
											数量,売価金額
							           	 FROM 
							           	(SELECT 
							                  	 AK_日別ﾒﾆｭｰF.企業CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日 AS 売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(AK_日別ﾒﾆｭｰF.数量) AS 数量,
												 SUM(AK_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN AK_日別ﾒﾆｭｰF
											        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
														ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
														AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
														AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
														AND WAK_履歴F.新売上日 = @NewUriDate
														AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_店舗ﾒﾆｭｰ
												    ON AK_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												   AND AK_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
							  					 WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
												 GROUP BY AK_日別ﾒﾆｭｰF.企業CD,
													 AK_日別ﾒﾆｭｰF.店舗CD,
													 M_店舗.業態CD,
													 WAK_履歴F.新売上日,
								                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														  ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS M_MENU 
								         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
								            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
								           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
								           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
								         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
								            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
								           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
								           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
								         WHERE M_MENU.企業CD = @KigyoCd  
								           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								)WWK_AK_日別ﾒﾆｭｰF
								ON A_日別ﾒﾆｭｰF.企業CD = WWK_AK_日別ﾒﾆｭｰF.企業CD
								AND A_日別ﾒﾆｭｰF.店舗CD = WWK_AK_日別ﾒﾆｭｰF.店舗CD
								AND A_日別ﾒﾆｭｰF.売上日 = WWK_AK_日別ﾒﾆｭｰF.売上日
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
								
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 日別ﾒﾆｭｰF
								INSERT INTO A_日別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別ﾒﾆｭｰF.企業CD,
											 AK_日別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
						                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別ﾒﾆｭｰF.数量) AS 数量,
											 SUM(AK_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別ﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY AK_日別ﾒﾆｭｰF.企業CD,
												 AK_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
							                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別ﾒﾆｭｰF 
								WHERE A_日別ﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別ﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別ﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc
								
							END
							
							
					--◆◆◆◆◆A_日別時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc

						IF @intwCnt = 0
							BEGIN
							--② 日別時間別ﾒﾆｭｰF 登録処理

								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
					           	(SELECT 
					                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
										 AK_日別時間別ﾒﾆｭｰF.店舗CD,
										 M_店舗.業態CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 AK_日別時間別ﾒﾆｭｰF.売上時,
										 AK_日別時間別ﾒﾆｭｰF.売上分,
					                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(AK_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(AK_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(AK_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(AK_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
											  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
											  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN AK_日別時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
												ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
												AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
												AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
												AND WAK_履歴F.新売上日 = @NewUriDate
												AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_店舗ﾒﾆｭｰ
										    ON AK_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
										   AND AK_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
					  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
					  					WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD,
											 AK_日別時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 AK_日別時間別ﾒﾆｭｰF.売上時,
											 AK_日別時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	

								IF @@error <> 0 GOTO Error_Proc
								
							END
						ELSE
							BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別時間別ﾒﾆｭｰF SET 
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別時間別ﾒﾆｭｰF.売価 = WWK_AK_日別時間別ﾒﾆｭｰF.売価,
								A_日別時間別ﾒﾆｭｰF.原価 = WWK_AK_日別時間別ﾒﾆｭｰF.原価,
								A_日別時間別ﾒﾆｭｰF.O数量 = (A_日別時間別ﾒﾆｭｰF.O数量 + WWK_AK_日別時間別ﾒﾆｭｰF.O数量),
								A_日別時間別ﾒﾆｭｰF.O売価金額 = (A_日別時間別ﾒﾆｭｰF.O売価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.O売価金額),
								A_日別時間別ﾒﾆｭｰF.O原価金額 = (A_日別時間別ﾒﾆｭｰF.O原価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.O原価金額),
								A_日別時間別ﾒﾆｭｰF.S数量 = (A_日別時間別ﾒﾆｭｰF.S数量 + WWK_AK_日別時間別ﾒﾆｭｰF.S数量),
								A_日別時間別ﾒﾆｭｰF.S売価金額 = (A_日別時間別ﾒﾆｭｰF.S売価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.S売価金額),
								A_日別時間別ﾒﾆｭｰF.S原価金額 = (A_日別時間別ﾒﾆｭｰF.S原価金額 + WWK_AK_日別時間別ﾒﾆｭｰF.S原価金額),
								A_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
											 AK_日別時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別時間別ﾒﾆｭｰF.売上時,
											 AK_日別時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(AK_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(AK_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(AK_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD,
												 AK_日別時間別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 AK_日別時間別ﾒﾆｭｰF.売上時,
												 AK_日別時間別ﾒﾆｭｰF.売上分,
							                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
						  					   ) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_AK_日別時間別ﾒﾆｭｰF
									ON A_日別時間別ﾒﾆｭｰF.企業CD = WWK_AK_日別時間別ﾒﾆｭｰF.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = WWK_AK_日別時間別ﾒﾆｭｰF.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = WWK_AK_日別時間別ﾒﾆｭｰF.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = WWK_AK_日別時間別ﾒﾆｭｰF.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = WWK_AK_日別時間別ﾒﾆｭｰF.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
							
								IF @@error <> 0 GOTO Error_Proc
							
								--③-2 反映先データにないデータが存在する場合は登録
								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
											 AK_日別時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別時間別ﾒﾆｭｰF.売上時,
											 AK_日別時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(AK_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(AK_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(AK_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											GROUP BY AK_日別時間別ﾒﾆｭｰF.企業CD,
												 AK_日別時間別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 AK_日別時間別ﾒﾆｭｰF.売上時,
												 AK_日別時間別ﾒﾆｭｰF.売上分,
							                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
						  					   ) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別時間別ﾒﾆｭｰF 
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			

								IF @@error <> 0 GOTO Error_Proc
							END

						--◆◆◆◆◆A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
						--① A_日別ﾒﾆｭｰﾌﾘｰ集計F データ存在チェック
						SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
						WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
						IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN

								--② 日別ﾒﾆｭｰﾌﾘｰ集計F 登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日, 
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額, 
									ﾕｰｻﾞID, 更新日付
								) 
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD,
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.店舗CD,
											WK_SUM.業態CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												WAK_履歴F.新売上日 AS 売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_店舗ﾒﾆｭｰ
												       ON AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
												      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
											  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END
										) WK_SUM
										INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
										   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU 
										LEFT JOIN M_店舗ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
										      AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新
								UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET 
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称
										     ELSE WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称
										     ELSE WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     ELSE WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 + WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 + WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 + WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID = @UserID,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
									INNER JOIN (
										SELECT
											企業CD, 店舗CD, @NewUriDate AS 売上日,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
											ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
											旧売上日, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
											数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額
										FROM (
											SELECT
												M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
												M_MENU.ﾒﾆｭｰCD, 
												M_MENU.ﾌﾘｰ1集計CD,
												M_MENU.ﾌﾘｰ2集計CD,
												M_MENU.ﾌﾘｰ3集計CD,
												M_MENU.旧売上日,
												M_MENU.ﾌﾘｰ1集計名称,
												M_MENU.ﾌﾘｰ2集計名称,
												M_MENU.ﾌﾘｰ3集計名称,
												CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
												CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
												CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
												CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
												CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
												     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
												CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
												     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
												CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
												数量, 売価金額
											FROM (
												SELECT 
													WK_SUM.企業CD,
													WK_SUM.店舗CD,
													WK_SUM.業態CD,
													WK_SUM.売上日,
													WK_SUM.ﾒﾆｭｰCD,
													WK_SUM.ﾌﾘｰ1集計CD,
													WK_SUM.ﾌﾘｰ2集計CD,
													WK_SUM.ﾌﾘｰ3集計CD,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.旧売上日,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
													VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
													WK_SUM.数量,
													WK_SUM.売価金額,
													WK_SUM.BUMON_CD,
													WK_SUM.MENU_NM,
													WK_SUM.BAIKA,
													WK_SUM.GENKA
												FROM (
													SELECT 
														SESSIONID, 作成日時,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														M_店舗.業態CD,
														WAK_履歴F.新売上日 AS 売上日,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
														SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														     ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
							 						FROM M_店舗 
														INNER JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F
														        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														INNER JOIN WAK_履歴F
														        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
														       AND WAK_履歴F.新売上日 = @NewUriDate
														       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														       AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
														LEFT JOIN M_店舗ﾒﾆｭｰ
														       ON AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
														      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
														      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
													WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
													  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
													GROUP BY 
														WAK_履歴F.SESSIONID,
														WAK_履歴F.作成日時,
														WAK_履歴F.新売上日,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														M_店舗.業態CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														     ELSE M_店舗ﾒﾆｭｰ.新売価 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														     ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS WK_SUM
												INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
												   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
												  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
											) AS M_MENU 
												LEFT JOIN M_店舗ﾒﾆｭｰ部門 
												       ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
												      AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
												      AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
												LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
												       ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
												      AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
												      AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
											WHERE M_MENU.企業CD = @KigyoCd  
											  AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F
									    ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
									   AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
									   AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
									   AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
									   AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
									   AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
									   AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WWK_AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
								WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
								
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
								)
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD,
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量, 売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.店舗CD,
											WK_SUM.業態CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												WAK_履歴F.新売上日 AS 売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId
												       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_店舗ﾒﾆｭｰ
												       ON AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
												      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
											  AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END
										) AS WK_SUM
										INNER JOIN VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
										   ON VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
										  AND VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU 
										LEFT JOIN M_店舗ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
										      AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU
								WHERE
									NOT EXISTS (
										SELECT * FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
										WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = MENU.企業CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = MENU.店舗CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = MENU.売上日 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = MENU.ﾌﾘｰ1集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = MENU.ﾌﾘｰ2集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = MENU.ﾌﾘｰ3集計CD
									)

								IF @@error <> 0 GOTO Error_Proc
								
							END

						--◆◆◆◆◆A_日別INOUTﾒﾆｭｰF◆◆◆◆◆
						--① A_日別INOUTﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUTﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN

								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額 
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
											 AK_日別INOUTﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
						                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別INOUTﾒﾆｭｰF.数量) AS 数量,
											 SUM(AK_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別INOUTﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別INOUTﾒﾆｭｰF 更新
								UPDATE A_日別INOUTﾒﾆｭｰF SET 
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUTﾒﾆｭｰF.売価 = WWK_AK_日別INOUTﾒﾆｭｰF.売価,
								A_日別INOUTﾒﾆｭｰF.原価 = WWK_AK_日別INOUTﾒﾆｭｰF.原価,
								A_日別INOUTﾒﾆｭｰF.数量 = (A_日別INOUTﾒﾆｭｰF.数量 + WWK_AK_日別INOUTﾒﾆｭｰF.数量),
								A_日別INOUTﾒﾆｭｰF.売価金額 = (A_日別INOUTﾒﾆｭｰF.売価金額 + WWK_AK_日別INOUTﾒﾆｭｰF.売価金額),
								A_日別INOUTﾒﾆｭｰF.原価金額 = (A_日別INOUTﾒﾆｭｰF.原価金額 + WWK_AK_日別INOUTﾒﾆｭｰF.原価金額),
								A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUTﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUTﾒﾆｭｰF 
								INNER JOIN (
									SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
												数量,売価,原価,売価金額,原価*数量 AS 原価金額
									FROM 
									(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
								           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
											CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
											CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
											CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
											CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
											数量,売価金額
							           	 FROM 
							           	(SELECT 
							                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日 AS 売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(AK_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(AK_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN AK_日別INOUTﾒﾆｭｰF
											        ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
														ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
														AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
														AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
														AND WAK_履歴F.新売上日 = @NewUriDate
														AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_店舗ﾒﾆｭｰ
												    ON AK_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												   AND AK_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							  					   AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
							  					 WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
												 GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD,
													 AK_日別INOUTﾒﾆｭｰF.店舗CD,
													 M_店舗.業態CD,
													 WAK_履歴F.新売上日,
													 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
								                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														  ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS M_MENU 
								         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
								            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
								           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
								           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
								         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
								            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
								           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
								           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
								         WHERE M_MENU.企業CD = @KigyoCd  
								           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								)WWK_AK_日別INOUTﾒﾆｭｰF
								ON A_日別INOUTﾒﾆｭｰF.企業CD = WWK_AK_日別INOUTﾒﾆｭｰF.企業CD
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = WWK_AK_日別INOUTﾒﾆｭｰF.店舗CD
								AND A_日別INOUTﾒﾆｭｰF.売上日 = WWK_AK_日別INOUTﾒﾆｭｰF.売上日
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WWK_AK_日別INOUTﾒﾆｭｰF.INOUT区分
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate
								
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 日別ﾒﾆｭｰF
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
											 AK_日別INOUTﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
						                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別INOUTﾒﾆｭｰF.数量) AS 数量,
											 SUM(AK_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別INOUTﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY AK_日別INOUTﾒﾆｭｰF.企業CD,
												 AK_日別INOUTﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別INOUTﾒﾆｭｰF 
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別INOUTﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分 
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc
								
							END
							
							
					--◆◆◆◆◆A_日別INOUT時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別INOUT時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUT時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc

						IF @intwCnt = 0
							BEGIN
							--② 日別時間別ﾒﾆｭｰF 登録処理

								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	

								IF @@error <> 0 GOTO Error_Proc

							END
						ELSE
							BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.売価 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売価,
								A_日別INOUT時間別ﾒﾆｭｰF.原価 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.原価,
								A_日別INOUT時間別ﾒﾆｭｰF.O数量 = (A_日別INOUT時間別ﾒﾆｭｰF.O数量 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.O数量),
								A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.O原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S数量 = (A_日別INOUT時間別ﾒﾆｭｰF.S数量 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.S数量),
								A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 + WWK_AK_日別INOUT時間別ﾒﾆｭｰF.S原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUT時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUT時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_AK_日別INOUT時間別ﾒﾆｭｰF
									ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
							
									IF @@error <> 0 GOTO Error_Proc
									
								--③-2 反映先データにないデータが存在する場合は登録
								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別INOUT時間別ﾒﾆｭｰF 
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			

								IF @@error <> 0 GOTO Error_Proc
							END
							
							
							
					END
				END
			ELSE
			-- ●●●●●売上日変更●●●●●
				BEGIN
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				IF  @numChkData IS NULL 
					BEGIN
						--◆◆◆◆◆A_日別ﾒﾆｭｰF◆◆◆◆◆
						--① A_日別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰF 
						WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
									(SELECT 
					                  	 A_日別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
					                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別ﾒﾆｭｰF.数量) AS 数量,
										 SUM(A_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
										 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別ﾒﾆｭｰF
										 	ON M_店舗.企業CD = A_日別ﾒﾆｭｰF.企業CD
										    AND M_店舗.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
										INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY A_日別ﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 WAK_履歴F.新売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												  ELSE M_ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END
										   ) AS M_MENU 	
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU


								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰF 更新
								UPDATE A_日別ﾒﾆｭｰF SET
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別ﾒﾆｭｰF.売価 = WWK_A_日別ﾒﾆｭｰF.売価,
								A_日別ﾒﾆｭｰF.原価 = WWK_A_日別ﾒﾆｭｰF.原価,
								A_日別ﾒﾆｭｰF.数量 = (A_日別ﾒﾆｭｰF.数量 + WWK_A_日別ﾒﾆｭｰF.数量),
								A_日別ﾒﾆｭｰF.売価金額 = (A_日別ﾒﾆｭｰF.売価金額 + WWK_A_日別ﾒﾆｭｰF.売価金額),
								A_日別ﾒﾆｭｰF.原価金額 = (A_日別ﾒﾆｭｰF.原価金額 + WWK_A_日別ﾒﾆｭｰF.原価金額),
								A_日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額 
						           	 FROM 
									(SELECT 
					                  	 A_日別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
					                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別ﾒﾆｭｰF.数量) AS 数量,
										 SUM(A_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
										 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別ﾒﾆｭｰF
										 	ON M_店舗.企業CD = A_日別ﾒﾆｭｰF.企業CD
										    AND M_店舗.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
										INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY A_日別ﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 WAK_履歴F.新売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												  ELSE M_ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END
										   ) AS M_MENU 	
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								) AS WWK_A_日別ﾒﾆｭｰF
								ON A_日別ﾒﾆｭｰF.企業CD = WWK_A_日別ﾒﾆｭｰF.企業CD
								AND A_日別ﾒﾆｭｰF.店舗CD = WWK_A_日別ﾒﾆｭｰF.店舗CD
								AND A_日別ﾒﾆｭｰF.売上日 = WWK_A_日別ﾒﾆｭｰF.売上日
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
					
								IF @@error <> 0 GOTO Error_Proc
					
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 								
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
									(SELECT 
					                  	 A_日別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
					                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別ﾒﾆｭｰF.数量) AS 数量,
										 SUM(A_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
										 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別ﾒﾆｭｰF
										 	ON M_店舗.企業CD = A_日別ﾒﾆｭｰF.企業CD
										    AND M_店舗.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
										INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										LEFT JOIN M_ﾒﾆｭｰ
											    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY A_日別ﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 WAK_履歴F.新売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												  ELSE M_ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												  ELSE M_ﾒﾆｭｰ.新原価 END
										   ) AS M_MENU 	
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別ﾒﾆｭｰF 
								WHERE A_日別ﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別ﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別ﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)
								
								IF @@error <> 0 GOTO Error_Proc
								
							END
					
					--◆◆◆◆◆A_日別時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
						BEGIN					
							--② 日別時間別ﾒﾆｭｰF 登録処理
							INSERT INTO A_日別時間別ﾒﾆｭｰF (
									企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
								    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
							SELECT  企業CD,店舗CD,@NewUriDate,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
									S数量,S売価金額,S数量*原価,@UserID, @varSysDate
							FROM 
							(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
						           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
									CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
									CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
									CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									O数量,O売価金額,S数量,S売価金額
					           	 FROM 
						           	(SELECT 
				                  	 A_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 A_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日 AS 売上日,
									 A_日別時間別ﾒﾆｭｰF.売上時,
									 A_日別時間別ﾒﾆｭｰF.売上分,
				                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 SUM(A_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
									 SUM(A_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
									 SUM(A_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
									 SUM(A_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
									 FROM M_店舗 
									 LEFT JOIN A_日別時間別ﾒﾆｭｰF
								        ON M_店舗.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
									 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
									GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 A_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日,
									 A_日別時間別ﾒﾆｭｰF.売上時,
									 A_日別時間別ﾒﾆｭｰF.売上分,
				                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END				                   	 
				  					   ) AS M_MENU 
						         LEFT JOIN M_ﾒﾆｭｰ部門 
						            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
						           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
						           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
						         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
						            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
						           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
						           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
						         WHERE M_MENU.企業CD = @KigyoCd  
						           AND M_MENU.店舗CD = @TenpoCd) AS MENU

							IF @@error <> 0 GOTO Error_Proc
						END
						ELSE
						BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別時間別ﾒﾆｭｰF SET 
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別時間別ﾒﾆｭｰF.売価 = WWK_A_日別時間別ﾒﾆｭｰF.売価,
								A_日別時間別ﾒﾆｭｰF.原価 = WWK_A_日別時間別ﾒﾆｭｰF.原価,
								A_日別時間別ﾒﾆｭｰF.O数量 = (A_日別時間別ﾒﾆｭｰF.O数量 + WWK_A_日別時間別ﾒﾆｭｰF.O数量),
								A_日別時間別ﾒﾆｭｰF.O売価金額 = (A_日別時間別ﾒﾆｭｰF.O売価金額 + WWK_A_日別時間別ﾒﾆｭｰF.O売価金額),
								A_日別時間別ﾒﾆｭｰF.O原価金額 = (A_日別時間別ﾒﾆｭｰF.O原価金額 + WWK_A_日別時間別ﾒﾆｭｰF.O原価金額),
								A_日別時間別ﾒﾆｭｰF.S数量 = (A_日別時間別ﾒﾆｭｰF.S数量 + WWK_A_日別時間別ﾒﾆｭｰF.S数量),
								A_日別時間別ﾒﾆｭｰF.S売価金額 = (A_日別時間別ﾒﾆｭｰF.S売価金額 + WWK_A_日別時間別ﾒﾆｭｰF.S売価金額),
								A_日別時間別ﾒﾆｭｰF.S原価金額 = (A_日別時間別ﾒﾆｭｰF.S原価金額 + WWK_A_日別時間別ﾒﾆｭｰF.S原価金額),
								A_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
				                  	 A_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 A_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日 AS 売上日,
									 A_日別時間別ﾒﾆｭｰF.売上時,
									 A_日別時間別ﾒﾆｭｰF.売上分,
				                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 SUM(A_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
									 SUM(A_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
									 SUM(A_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
									 SUM(A_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
									 FROM M_店舗 
									 LEFT JOIN A_日別時間別ﾒﾆｭｰF
								        ON M_店舗.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
									 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
									GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 A_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日,
									 A_日別時間別ﾒﾆｭｰF.売上時,
									 A_日別時間別ﾒﾆｭｰF.売上分,
				                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END
				  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_A_日別時間別ﾒﾆｭｰF
									ON A_日別時間別ﾒﾆｭｰF.企業CD = WWK_A_日別時間別ﾒﾆｭｰF.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = WWK_A_日別時間別ﾒﾆｭｰF.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = WWK_A_日別時間別ﾒﾆｭｰF.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = WWK_A_日別時間別ﾒﾆｭｰF.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = WWK_A_日別時間別ﾒﾆｭｰF.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
						
								IF @@error <> 0 GOTO Error_Proc

								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別時間別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
									    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
				                  	 A_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 A_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日 AS 売上日,
									 A_日別時間別ﾒﾆｭｰF.売上時,
									 A_日別時間別ﾒﾆｭｰF.売上分,
				                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 SUM(A_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
									 SUM(A_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
									 SUM(A_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
									 SUM(A_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
									 FROM M_店舗 
									 LEFT JOIN A_日別時間別ﾒﾆｭｰF
								        ON M_店舗.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
									 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
									GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 A_日別時間別ﾒﾆｭｰF.店舗CD,
									 WAK_履歴F.新売上日,
									 A_日別時間別ﾒﾆｭｰF.売上時,
									 A_日別時間別ﾒﾆｭｰF.売上分,
				                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
										  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
				                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
										  ELSE M_ﾒﾆｭｰ.新売価 END,
				                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
										  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
										  ELSE M_ﾒﾆｭｰ.新原価 END
				  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別時間別ﾒﾆｭｰF 
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			
									
								IF @@error <> 0 GOTO Error_Proc
						END

						--◆◆◆◆◆A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
						--① A_日別ﾒﾆｭｰﾌﾘｰ集計F データ存在チェック
						SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
						WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
								
						IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰﾌﾘｰ集計F 登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額,
									ﾕｰｻﾞID,更新日付
								) 
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD, 
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.業態CD,
											WK_SUM.店舗CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												WAK_履歴F.新売上日 AS 売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN A_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_ﾒﾆｭｰ
												       ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
												      AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
												      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
											  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END
										) WK_SUM
										INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
										   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU
										LEFT JOIN M_ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
										      AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新
								UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称
										     ELSE WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称
										     ELSE WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     ELSE WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 + WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 + WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 + WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID = @UserID,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
									INNER JOIN (
										SELECT
											企業CD, 店舗CD, @NewUriDate AS 売上日,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
											ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
											旧売上日, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
											数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額
										FROM (
											SELECT
												M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
												M_MENU.ﾒﾆｭｰCD, 
												M_MENU.ﾌﾘｰ1集計CD,
												M_MENU.ﾌﾘｰ2集計CD,
												M_MENU.ﾌﾘｰ3集計CD,
												M_MENU.旧売上日,
												M_MENU.ﾌﾘｰ1集計名称,
												M_MENU.ﾌﾘｰ2集計名称,
												M_MENU.ﾌﾘｰ3集計名称,
												CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
												CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
												CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
												CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
												CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
												CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
												CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
												数量, 売価金額 
											FROM (
												SELECT 
													WK_SUM.企業CD,
													WK_SUM.業態CD,
													WK_SUM.店舗CD,
													WK_SUM.売上日,
													WK_SUM.ﾒﾆｭｰCD,
													WK_SUM.ﾌﾘｰ1集計CD,
													WK_SUM.ﾌﾘｰ2集計CD,
													WK_SUM.ﾌﾘｰ3集計CD,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.旧売上日,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
													WK_SUM.数量,
													WK_SUM.売価金額,
													WK_SUM.BUMON_CD,
													WK_SUM.MENU_NM,
													WK_SUM.BAIKA,
													WK_SUM.GENKA
												FROM (
													SELECT 
														SESSIONID, 作成日時,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														M_店舗.業態CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														WAK_履歴F.新売上日 AS 売上日,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
														SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
														     ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
														     ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
													FROM M_店舗 
														INNER JOIN A_日別ﾒﾆｭｰﾌﾘｰ集計F
														        ON M_店舗.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND M_店舗.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														INNER JOIN WAK_履歴F
														        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
														       AND WAK_履歴F.新売上日 = @NewUriDate
														       AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
														       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														       AND WAK_履歴F.SESSIONID = @WkSessionId
														       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
														LEFT JOIN M_ﾒﾆｭｰ
														       ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
														      AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
														      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
													WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
													  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
													GROUP BY A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														WAK_履歴F.SESSIONID,
														WAK_履歴F.作成日時,
														WAK_履歴F.新売上日,
														M_店舗.業態CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
														ELSE M_ﾒﾆｭｰ.新売価 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
														ELSE M_ﾒﾆｭｰ.新原価 END
												) AS WK_SUM
												INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
												   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
											) AS M_MENU
												LEFT JOIN M_ﾒﾆｭｰ部門 
												       ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
												      AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
												      AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
												LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
												       ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
												      AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
												      AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
											WHERE M_MENU.企業CD = @KigyoCd  
											AND M_MENU.店舗CD = @TenpoCd
										) AS MENU
									) AS WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F
									      ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
									     AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
									     AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
									     AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
									     AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
									     AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
									     AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
								WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
					
								IF @@error <> 0 GOTO Error_Proc
					
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額,
									ﾕｰｻﾞID, 更新日付
								)
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD,
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量, 売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.業態CD,
											WK_SUM.店舗CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												WAK_履歴F.新売上日 AS 売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN A_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId
												       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_ﾒﾆｭｰ
												       ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
												      AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
												      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
											  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												M_店舗.業態CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
												     ELSE M_ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
												     ELSE M_ﾒﾆｭｰ.新原価 END
										) WK_SUM
										INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
										   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU 
										LEFT JOIN M_ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
										      AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU
			  				WHERE
			  					NOT EXISTS (
			  						SELECT * FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
										WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = MENU.企業CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = MENU.店舗CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = MENU.売上日 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = MENU.ﾌﾘｰ1集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = MENU.ﾌﾘｰ2集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = MENU.ﾌﾘｰ3集計CD
									)

								IF @@error <> 0 GOTO Error_Proc

							END
						
						--◆◆◆◆◆A_日別INOUTﾒﾆｭｰF◆◆◆◆◆
						--① A_日別INOUTﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUTﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
										企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 A_日別INOUTﾒﾆｭｰF.売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(A_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(A_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN A_日別INOUTﾒﾆｭｰF
										         ON M_店舗.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
											     AND M_店舗.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
												 ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
												 AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
												 AND WAK_履歴F.新売上日 = @NewUriDate
												 AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												 AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_ﾒﾆｭｰ
											     ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											     AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					     AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											     WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
						  					     GROUP BY 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 A_日別INOUTﾒﾆｭｰF.売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END
												 ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別INOUTﾒﾆｭｰF 更新
								UPDATE A_日別INOUTﾒﾆｭｰF SET 
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUTﾒﾆｭｰF.売価 = WWK_A_日別INOUTﾒﾆｭｰF.売価,
								A_日別INOUTﾒﾆｭｰF.原価 = WWK_A_日別INOUTﾒﾆｭｰF.原価,
								A_日別INOUTﾒﾆｭｰF.数量 = (A_日別INOUTﾒﾆｭｰF.数量 + WWK_A_日別INOUTﾒﾆｭｰF.数量),
								A_日別INOUTﾒﾆｭｰF.売価金額 = (A_日別INOUTﾒﾆｭｰF.売価金額 + WWK_A_日別INOUTﾒﾆｭｰF.売価金額),
								A_日別INOUTﾒﾆｭｰF.原価金額 = (A_日別INOUTﾒﾆｭｰF.原価金額 + WWK_A_日別INOUTﾒﾆｭｰF.原価金額),
								A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUTﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUTﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 A_日別INOUTﾒﾆｭｰF.売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(A_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(A_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN A_日別INOUTﾒﾆｭｰF
										         ON M_店舗.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
											     AND M_店舗.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
												 ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
												 AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
												 AND WAK_履歴F.新売上日 = @NewUriDate
												 AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
												 AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												 AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_ﾒﾆｭｰ
											     ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											     AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					     AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											     WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
						  					   	 GROUP BY 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 A_日別INOUTﾒﾆｭｰF.売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END
						  					    ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								) AS WWK_A_日別INOUTﾒﾆｭｰF
								ON A_日別INOUTﾒﾆｭｰF.企業CD = WWK_A_日別INOUTﾒﾆｭｰF.企業CD
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = WWK_A_日別INOUTﾒﾆｭｰF.店舗CD
								AND A_日別INOUTﾒﾆｭｰF.売上日 = WWK_A_日別INOUTﾒﾆｭｰF.売上日
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WWK_A_日別INOUTﾒﾆｭｰF.INOUT区分
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate
					
								IF @@error <> 0 GOTO Error_Proc
					
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
										企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 								
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									    数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 A_日別INOUTﾒﾆｭｰF.売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(A_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(A_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN A_日別INOUTﾒﾆｭｰF
										         ON M_店舗.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
											     AND M_店舗.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
												 ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
												 AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
												 AND WAK_履歴F.新売上日 = @NewUriDate
												 AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
												 AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												 AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_ﾒﾆｭｰ
											     ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
											     AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						  					     AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
											     WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
											     GROUP BY 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
							                   	 M_店舗.業態CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 A_日別INOUTﾒﾆｭｰF.売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
													  ELSE M_ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
													  ELSE M_ﾒﾆｭｰ.新原価 END
						  					    ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別INOUTﾒﾆｭｰF 
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別INOUTﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分 
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc

							END
						
					--◆◆◆◆◆A_日別INOUT時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別INOUT時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUT時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
						BEGIN					
							--② 日別時間別ﾒﾆｭｰF 登録処理
							INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
									企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
								    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
							SELECT  企業CD,店舗CD,@NewUriDate,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
									S数量,S売価金額,S数量*原価,@UserID, @varSysDate
							FROM 
							(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
						           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
									CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
									CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
									CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
									CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									O数量,O売価金額,S数量,S売価金額
					           	 FROM 
					           	(SELECT 
					                  	 A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別INOUT時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_ﾒﾆｭｰ
										    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
										   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
					  					   AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
										A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日,
										 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
						         LEFT JOIN M_ﾒﾆｭｰ部門 
						            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
						           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
						           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
						         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
						            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
						           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
						           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
						         WHERE M_MENU.企業CD = @KigyoCd  
						           AND M_MENU.店舗CD = @TenpoCd) AS MENU

							IF @@error <> 0 GOTO Error_Proc
						END
						ELSE
						BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.売価 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売価,
								A_日別INOUT時間別ﾒﾆｭｰF.原価 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.原価,
								A_日別INOUT時間別ﾒﾆｭｰF.O数量 = (A_日別INOUT時間別ﾒﾆｭｰF.O数量 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.O数量),
								A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.O売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.O原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S数量 = (A_日別INOUT時間別ﾒﾆｭｰF.S数量 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.S数量),
								A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.S売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.S原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUT時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUT時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
					           	(SELECT 
					                  	 A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別INOUT時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_ﾒﾆｭｰ
										    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
										   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
					  					   AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
										A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日,
										 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_A_日別INOUT時間別ﾒﾆｭｰF
									ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
						
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
										企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
									    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
					           	(SELECT 
					                  	 A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別INOUT時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
											ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
											AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
											AND WAK_履歴F.新売上日 = @NewUriDate
											AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
											AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
											AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_ﾒﾆｭｰ
										    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
										   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
					  					   AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
										WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY 
										A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
					                   	 M_店舗.業態CD,
										 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
										 WAK_履歴F.新売上日,
										 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
										 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.売価 
											  ELSE M_ﾒﾆｭｰ.新売価 END,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_ﾒﾆｭｰ.原価 
											  ELSE M_ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
							         LEFT JOIN M_ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
							           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別INOUT時間別ﾒﾆｭｰF 
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			
									
							IF @@error <> 0 GOTO Error_Proc
						
						END
					END
					
				ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
					BEGIN

						--◆◆◆◆◆A_日別ﾒﾆｭｰF◆◆◆◆◆
						--① A_日別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN

								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
							           	(SELECT 
							                  	 A_日別ﾒﾆｭｰF.企業CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日 AS 売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(A_日別ﾒﾆｭｰF.数量) AS 数量,
												 SUM(A_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN A_日別ﾒﾆｭｰF
											        ON M_店舗.企業CD = A_日別ﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
														ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
														AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
														AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
														AND WAK_履歴F.新売上日 = @NewUriDate
														AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_店舗ﾒﾆｭｰ
												    ON A_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												   AND A_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							  					   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
							  					 WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
												 GROUP BY A_日別ﾒﾆｭｰF.企業CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰF 更新
								UPDATE A_日別ﾒﾆｭｰF SET 
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別ﾒﾆｭｰF.売価 = WWK_A_日別ﾒﾆｭｰF.売価,
								A_日別ﾒﾆｭｰF.原価 = WWK_A_日別ﾒﾆｭｰF.原価,
								A_日別ﾒﾆｭｰF.数量 = (A_日別ﾒﾆｭｰF.数量 + WWK_A_日別ﾒﾆｭｰF.数量),
								A_日別ﾒﾆｭｰF.売価金額 = (A_日別ﾒﾆｭｰF.売価金額 + WWK_A_日別ﾒﾆｭｰF.売価金額),
								A_日別ﾒﾆｭｰF.原価金額 = (A_日別ﾒﾆｭｰF.原価金額 + WWK_A_日別ﾒﾆｭｰF.原価金額),
								A_日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰF 
								INNER JOIN (
									SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
												数量,売価,原価,売価金額,原価*数量 AS 原価金額
									FROM 
									(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
								           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
											CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
											CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
											CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
											CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
											数量,売価金額
							           	 FROM 
							           	(SELECT 
							                  	 A_日別ﾒﾆｭｰF.企業CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日 AS 売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(A_日別ﾒﾆｭｰF.数量) AS 数量,
												 SUM(A_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN A_日別ﾒﾆｭｰF
											        ON M_店舗.企業CD = A_日別ﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
														ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
														AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
														AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
														AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
														AND WAK_履歴F.新売上日 = @NewUriDate
														AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_店舗ﾒﾆｭｰ
												    ON A_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												   AND A_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							  					   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
							  					 WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
												 GROUP BY A_日別ﾒﾆｭｰF.企業CD,
													 A_日別ﾒﾆｭｰF.店舗CD,
													 M_店舗.業態CD,
													 WAK_履歴F.新売上日,
								                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														  ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS M_MENU 
								         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
								            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
								           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
								           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
								         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
								            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
								           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
								           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
								         WHERE M_MENU.企業CD = @KigyoCd  
								           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								)WWK_A_日別ﾒﾆｭｰF
								ON A_日別ﾒﾆｭｰF.企業CD = WWK_A_日別ﾒﾆｭｰF.企業CD
								AND A_日別ﾒﾆｭｰF.店舗CD = WWK_A_日別ﾒﾆｭｰF.店舗CD
								AND A_日別ﾒﾆｭｰF.売上日 = WWK_A_日別ﾒﾆｭｰF.売上日
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別ﾒﾆｭｰF.売上日 = @NewUriDate
								
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 日別ﾒﾆｭｰF
								INSERT INTO A_日別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別ﾒﾆｭｰF.企業CD,
											 A_日別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
						                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別ﾒﾆｭｰF.数量) AS 数量,
											 SUM(A_日別ﾒﾆｭｰF.売価金額) AS 売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別ﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY A_日別ﾒﾆｭｰF.企業CD,
												 A_日別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
							                   	 A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別ﾒﾆｭｰF 
								WHERE A_日別ﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別ﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別ﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc
								
							END
							
					--◆◆◆◆◆A_日別時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc

						IF @intwCnt = 0
							BEGIN
							--② 日別時間別ﾒﾆｭｰF 登録処理

								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
					           	(SELECT 
					                  	 A_日別時間別ﾒﾆｭｰF.企業CD,
										 A_日別時間別ﾒﾆｭｰF.店舗CD,
										 M_店舗.業態CD,
										 WAK_履歴F.新売上日 AS 売上日,
										 A_日別時間別ﾒﾆｭｰF.売上時,
										 A_日別時間別ﾒﾆｭｰF.売上分,
					                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
										 SUM(A_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
										 SUM(A_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
										 SUM(A_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
										 SUM(A_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
											  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
											  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
					                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
											  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
					                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
											  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
											  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
										 FROM M_店舗 
										 LEFT JOIN A_日別時間別ﾒﾆｭｰF
									        ON M_店舗.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
										   AND M_店舗.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
										 INNER JOIN WAK_履歴F
												ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
												AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
												AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
												AND WAK_履歴F.新売上日 = @NewUriDate
												AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										 LEFT JOIN M_店舗ﾒﾆｭｰ
										    ON A_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
										   AND A_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
					  					   AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
					  					WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
										GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD,
											 A_日別時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 A_日別時間別ﾒﾆｭｰF.売上時,
											 A_日別時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
					  					   ) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	

								IF @@error <> 0 GOTO Error_Proc

							END
						ELSE
							BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別時間別ﾒﾆｭｰF SET 
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別時間別ﾒﾆｭｰF.売価 = WWK_A_日別時間別ﾒﾆｭｰF.売価,
								A_日別時間別ﾒﾆｭｰF.原価 = WWK_A_日別時間別ﾒﾆｭｰF.原価,
								A_日別時間別ﾒﾆｭｰF.O数量 = (A_日別時間別ﾒﾆｭｰF.O数量 + WWK_A_日別時間別ﾒﾆｭｰF.O数量),
								A_日別時間別ﾒﾆｭｰF.O売価金額 = (A_日別時間別ﾒﾆｭｰF.O売価金額 + WWK_A_日別時間別ﾒﾆｭｰF.O売価金額),
								A_日別時間別ﾒﾆｭｰF.O原価金額 = (A_日別時間別ﾒﾆｭｰF.O原価金額 + WWK_A_日別時間別ﾒﾆｭｰF.O原価金額),
								A_日別時間別ﾒﾆｭｰF.S数量 = (A_日別時間別ﾒﾆｭｰF.S数量 + WWK_A_日別時間別ﾒﾆｭｰF.S数量),
								A_日別時間別ﾒﾆｭｰF.S売価金額 = (A_日別時間別ﾒﾆｭｰF.S売価金額 + WWK_A_日別時間別ﾒﾆｭｰF.S売価金額),
								A_日別時間別ﾒﾆｭｰF.S原価金額 = (A_日別時間別ﾒﾆｭｰF.S原価金額 + WWK_A_日別時間別ﾒﾆｭｰF.S原価金額),
								A_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別時間別ﾒﾆｭｰF.企業CD,
											 A_日別時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別時間別ﾒﾆｭｰF.売上時,
											 A_日別時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(A_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(A_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(A_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD,
												 A_日別時間別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 A_日別時間別ﾒﾆｭｰF.売上時,
												 A_日別時間別ﾒﾆｭｰF.売上分,
							                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
						  					   ) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_A_日別時間別ﾒﾆｭｰF
									ON A_日別時間別ﾒﾆｭｰF.企業CD = WWK_A_日別時間別ﾒﾆｭｰF.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = WWK_A_日別時間別ﾒﾆｭｰF.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = WWK_A_日別時間別ﾒﾆｭｰF.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = WWK_A_日別時間別ﾒﾆｭｰF.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = WWK_A_日別時間別ﾒﾆｭｰF.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
							
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 反映先データにないデータが存在する場合は登録
								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別時間別ﾒﾆｭｰF.企業CD,
											 A_日別時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別時間別ﾒﾆｭｰF.売上時,
											 A_日別時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(A_日別時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(A_日別時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(A_日別時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											GROUP BY A_日別時間別ﾒﾆｭｰF.企業CD,
												 A_日別時間別ﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 A_日別時間別ﾒﾆｭｰF.売上時,
												 A_日別時間別ﾒﾆｭｰF.売上分,
							                   	 A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
						  					   ) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別時間別ﾒﾆｭｰF 
									WHERE A_日別時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			

								IF @@error <> 0 GOTO Error_Proc
							END

						--◆◆◆◆◆A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
						--① A_日別ﾒﾆｭｰﾌﾘｰ集計F データ存在チェック
						SELECT @intwCnt = COUNT(*)
						FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
						WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
						
						IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN
								--② 日別ﾒﾆｭｰﾌﾘｰ集計F 登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額, 
									ﾕｰｻﾞID, 更新日付
								) 
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD, 
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量, 売価金額
									FROM (
										SELECT
											WK_SUM.企業CD,
											WK_SUM.店舗CD,
											WK_SUM.業態CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT
												SESSIONID, 作成日時,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												WAK_履歴F.新売上日 AS 売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN A_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId
												       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_店舗ﾒﾆｭｰ
												       ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
												      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
											  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY 
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END
										) WK_SUM
										INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
										   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
										  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU 
										LEFT JOIN M_店舗ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
										      AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新
								UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET 
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称
										     ELSE WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称
										     ELSE WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称 
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称 = 
										CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 > WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.旧売上日 
										     THEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     ELSE WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称
										     END,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量 + WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額 + WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 = (A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額 + WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額),
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID = @UserID,
									A_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付 = @varSysDate
								FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
									INNER JOIN (
										SELECT
											企業CD, 店舗CD, @NewUriDate AS 売上日,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
											ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
											旧売上日, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
											ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
											数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額
										FROM (
											SELECT
												M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
												M_MENU.ﾒﾆｭｰCD, 
												M_MENU.ﾌﾘｰ1集計CD,
												M_MENU.ﾌﾘｰ2集計CD,
												M_MENU.ﾌﾘｰ3集計CD,
												M_MENU.旧売上日, 
												M_MENU.ﾌﾘｰ1集計名称,
												M_MENU.ﾌﾘｰ2集計名称,
												M_MENU.ﾌﾘｰ3集計名称,
												CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
												CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
												CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
												CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
												CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
												     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
												CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
												     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
												CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
												数量, 売価金額
											FROM (
												SELECT 
													WK_SUM.企業CD,
													WK_SUM.店舗CD,
													WK_SUM.業態CD,
													WK_SUM.売上日,
													WK_SUM.ﾒﾆｭｰCD,
													WK_SUM.ﾌﾘｰ1集計CD,
													WK_SUM.ﾌﾘｰ2集計CD,
													WK_SUM.ﾌﾘｰ3集計CD,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.旧売上日,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
													VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
													WK_SUM.数量,
													WK_SUM.売価金額,
													WK_SUM.BUMON_CD,
													WK_SUM.MENU_NM,
													WK_SUM.BAIKA,
													WK_SUM.GENKA
												FROM (
													SELECT 
														SESSIONID, 作成日時,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														M_店舗.業態CD,
														WAK_履歴F.新売上日 AS 売上日,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
														SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														     ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
													FROM M_店舗 
														INNER JOIN A_日別ﾒﾆｭｰﾌﾘｰ集計F
														        ON M_店舗.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND M_店舗.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														INNER JOIN WAK_履歴F
														        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
														       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
														       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
														       AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
														       AND WAK_履歴F.新売上日 = @NewUriDate
														       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														       AND WAK_履歴F.SESSIONID = @WkSessionId
														       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
														LEFT JOIN M_店舗ﾒﾆｭｰ
														       ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
														      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
														      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
													WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
													  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
													GROUP BY
														WAK_履歴F.SESSIONID,
														WAK_履歴F.作成日時,
														WAK_履歴F.新売上日,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
														M_店舗.業態CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
														A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														     ELSE M_店舗ﾒﾆｭｰ.新売価 END,
														CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														     ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) WK_SUM
												INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
												   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
												  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
											) AS M_MENU 
												LEFT JOIN M_店舗ﾒﾆｭｰ部門 
												       ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
												      AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
												      AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
												LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
												       ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
												      AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
												      AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
											WHERE M_MENU.企業CD = @KigyoCd  
											  AND M_MENU.店舗CD = @TenpoCd
										) AS MENU
									) WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F
								     ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
								    AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
								    AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
								    AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD
								    AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
								    AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
								    AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = WWK_A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
								WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd 
								  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @NewUriDate
								
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 反映先データにないデータが存在する場合は登録
								INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
									企業CD, 店舗CD, 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価金額,
									ﾕｰｻﾞID, 更新日付
								) 
								SELECT
									企業CD, 店舗CD, @NewUriDate AS 売上日,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
									ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
									ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
									数量, 売価, 原価, 売価金額, 原価*数量 AS 原価金額,
									@UserID, @varSysDate
								FROM (
									SELECT
										M_MENU.企業CD, M_MENU.店舗CD, M_MENU.売上日,
										M_MENU.ﾒﾆｭｰCD, 
										M_MENU.ﾌﾘｰ1集計CD,
										M_MENU.ﾌﾘｰ2集計CD,
										M_MENU.ﾌﾘｰ3集計CD,
										M_MENU.ﾌﾘｰ1集計名称,
										M_MENU.ﾌﾘｰ2集計名称,
										M_MENU.ﾌﾘｰ3集計名称,
										CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
										     ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
										     ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量, 売価金額
									FROM (
										SELECT 
											WK_SUM.企業CD,
											WK_SUM.店舗CD,
											WK_SUM.業態CD,
											WK_SUM.売上日,
											WK_SUM.ﾒﾆｭｰCD,
											WK_SUM.ﾌﾘｰ1集計CD,
											WK_SUM.ﾌﾘｰ2集計CD,
											WK_SUM.ﾌﾘｰ3集計CD,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計名称,
											VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計名称,
											WK_SUM.数量,
											WK_SUM.売価金額,
											WK_SUM.BUMON_CD,
											WK_SUM.MENU_NM,
											WK_SUM.BAIKA,
											WK_SUM.GENKA
										FROM (
											SELECT 
												SESSIONID, 作成日時,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												WAK_履歴F.新売上日 AS 売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.数量) AS 数量,
												SUM(A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額) AS 売価金額,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											FROM M_店舗 
												INNER JOIN A_日別ﾒﾆｭｰﾌﾘｰ集計F
												        ON M_店舗.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND M_店舗.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												INNER JOIN WAK_履歴F
												        ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
												       AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
												       AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
												       AND WAK_履歴F.新売上日 = @NewUriDate
												       AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
												       AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												       AND WAK_履歴F.SESSIONID = @WkSessionId
												       AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												LEFT JOIN M_店舗ﾒﾆｭｰ
												       ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
												      AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
											WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd 
											  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
											GROUP BY
												WAK_履歴F.SESSIONID,
												WAK_履歴F.作成日時,
												WAK_履歴F.新売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
												M_店舗.業態CD,
												WAK_履歴F.新売上日,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
												A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												     ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												     ELSE M_店舗ﾒﾆｭｰ.新売価 END,
												CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												     WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												     ELSE M_店舗ﾒﾆｭｰ.新原価 END
										) AS WK_SUM
											INNER JOIN VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得
											   ON VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.SESSIONID = WK_SUM.SESSIONID
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.作成日時 = WK_SUM.作成日時
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.企業CD = WK_SUM.企業CD
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.店舗CD = WK_SUM.店舗CD
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.売上日 = WK_SUM.売上日
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ1集計CD = WK_SUM.ﾌﾘｰ1集計CD
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ2集計CD = WK_SUM.ﾌﾘｰ2集計CD
											  AND VA_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得.ﾌﾘｰ3集計CD = WK_SUM.ﾌﾘｰ3集計CD
									) AS M_MENU 
										LEFT JOIN M_店舗ﾒﾆｭｰ部門 
										       ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
										      AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
										      AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
										LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
										       ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
										      AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
										      AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
									WHERE M_MENU.企業CD = @KigyoCd  
									  AND M_MENU.店舗CD = @TenpoCd
								) AS MENU
								WHERE 
									NOT EXISTS (
										SELECT * FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
										WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = MENU.企業CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = MENU.店舗CD 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = MENU.売上日 
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD = MENU.ﾌﾘｰ1集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD = MENU.ﾌﾘｰ2集計CD
										  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD = MENU.ﾌﾘｰ3集計CD
									)

								IF @@error <> 0 GOTO Error_Proc
								
							END

						--◆◆◆◆◆A_日別INOUTﾒﾆｭｰF◆◆◆◆◆
						--① A_日別INOUTﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUTﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc
						
						IF @intwCnt = 0
							BEGIN

								--② 日別ﾒﾆｭｰF
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額 
						           	 FROM 
						           	(SELECT 
						                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
											 A_日別INOUTﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別INOUTﾒﾆｭｰF.INOUT区分,
						                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別INOUTﾒﾆｭｰF.数量) AS 数量,
											 SUM(A_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別INOUTﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY A_日別INOUTﾒﾆｭｰF.企業CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU

								IF @@error <> 0 GOTO Error_Proc
							END
						ELSE
							BEGIN
								--③-1 A_日別INOUTﾒﾆｭｰF 更新
								UPDATE A_日別INOUTﾒﾆｭｰF SET 
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUTﾒﾆｭｰF.売価 = WWK_A_日別INOUTﾒﾆｭｰF.売価,
								A_日別INOUTﾒﾆｭｰF.原価 = WWK_A_日別INOUTﾒﾆｭｰF.原価,
								A_日別INOUTﾒﾆｭｰF.数量 = (A_日別INOUTﾒﾆｭｰF.数量 + WWK_A_日別INOUTﾒﾆｭｰF.数量),
								A_日別INOUTﾒﾆｭｰF.売価金額 = (A_日別INOUTﾒﾆｭｰF.売価金額 + WWK_A_日別INOUTﾒﾆｭｰF.売価金額),
								A_日別INOUTﾒﾆｭｰF.原価金額 = (A_日別INOUTﾒﾆｭｰF.原価金額 + WWK_A_日別INOUTﾒﾆｭｰF.原価金額),
								A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUTﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUTﾒﾆｭｰF 
								INNER JOIN (
									SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
												数量,売価,原価,売価金額,原価*数量 AS 原価金額
									FROM 
									(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
								           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
											CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
											CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
											CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
											CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
												 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
											CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
												 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
											数量,売価金額
							           	 FROM 
							           	(SELECT 
							                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日 AS 売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
												 SUM(A_日別INOUTﾒﾆｭｰF.数量) AS 数量,
												 SUM(A_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
												 FROM M_店舗 
												 LEFT JOIN A_日別INOUTﾒﾆｭｰF
											        ON M_店舗.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
												   AND M_店舗.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
												 INNER JOIN WAK_履歴F
														ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
														AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
														AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
														AND WAK_履歴F.新売上日 = @NewUriDate
														AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
														AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
														AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
												 LEFT JOIN M_店舗ﾒﾆｭｰ
												    ON A_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
												   AND A_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							  					   AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
							  					 WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
												 GROUP BY A_日別INOUTﾒﾆｭｰF.企業CD,
													 A_日別INOUTﾒﾆｭｰF.店舗CD,
													 M_店舗.業態CD,
													 WAK_履歴F.新売上日,
													 A_日別INOUTﾒﾆｭｰF.INOUT区分,
								                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
														  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
								                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
														  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
								                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
														  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
														  ELSE M_店舗ﾒﾆｭｰ.新原価 END
												) AS M_MENU 
								         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
								            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
								           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
								           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
								         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
								            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
								           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
								           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
								         WHERE M_MENU.企業CD = @KigyoCd  
								           AND M_MENU.店舗CD = @TenpoCd) AS MENU
								)WWK_A_日別INOUTﾒﾆｭｰF
								ON A_日別INOUTﾒﾆｭｰF.企業CD = WWK_A_日別INOUTﾒﾆｭｰF.企業CD
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = WWK_A_日別INOUTﾒﾆｭｰF.店舗CD
								AND A_日別INOUTﾒﾆｭｰF.売上日 = WWK_A_日別INOUTﾒﾆｭｰF.売上日
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = WWK_A_日別INOUTﾒﾆｭｰF.INOUT区分
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUTﾒﾆｭｰF.売上日 = @NewUriDate
								
								IF @@error <> 0 GOTO Error_Proc
								
								--③-2 日別ﾒﾆｭｰF
								INSERT INTO A_日別INOUTﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											数量,売価,原価,売価金額,原価*数量 AS 原価金額,@UserID, @varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										数量,売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別INOUTﾒﾆｭｰF.企業CD,
											 A_日別INOUTﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別INOUTﾒﾆｭｰF.INOUT区分,
						                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別INOUTﾒﾆｭｰF.数量) AS 数量,
											 SUM(A_日別INOUTﾒﾆｭｰF.売価金額) AS 売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別INOUTﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY A_日別INOUTﾒﾆｭｰF.企業CD,
												 A_日別INOUTﾒﾆｭｰF.店舗CD,
												 M_店舗.業態CD,
												 WAK_履歴F.新売上日,
												 A_日別INOUTﾒﾆｭｰF.INOUT区分,
							                   	 A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
													  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
							                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
													  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
							                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
													  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
													  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
			  					WHERE NOT EXISTS 
								(SELECT * FROM A_日別INOUTﾒﾆｭｰF 
								WHERE A_日別INOUTﾒﾆｭｰF.企業CD = MENU.企業CD 
								AND A_日別INOUTﾒﾆｭｰF.店舗CD = MENU.店舗CD 
								AND A_日別INOUTﾒﾆｭｰF.売上日 = MENU.売上日 
								AND A_日別INOUTﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分 
								AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
								)

								IF @@error <> 0 GOTO Error_Proc
								
							END
							
					--◆◆◆◆◆A_日別INOUT時間別ﾒﾆｭｰF◆◆◆◆◆
					
						--① A_日別INOUT時間別ﾒﾆｭｰF データ存在チェック
					    SELECT @intwCnt = COUNT(*)
						FROM A_日別INOUT時間別ﾒﾆｭｰF 
		     			WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @NewUriDate
								
					    IF @@error <> 0 GOTO Error_Proc

						IF @intwCnt = 0
							BEGIN
							--② 日別時間別ﾒﾆｭｰF 登録処理

								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別INOUT時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	

								IF @@error <> 0 GOTO Error_Proc

							END
						ELSE
							BEGIN
							--③-1 日別時間別ﾒﾆｭｰF 更新処理
								UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
								A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
								A_日別INOUT時間別ﾒﾆｭｰF.売価 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売価,
								A_日別INOUT時間別ﾒﾆｭｰF.原価 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.原価,
								A_日別INOUT時間別ﾒﾆｭｰF.O数量 = (A_日別INOUT時間別ﾒﾆｭｰF.O数量 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.O数量),
								A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O売価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.O売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.O原価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.O原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S数量 = (A_日別INOUT時間別ﾒﾆｭｰF.S数量 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.S数量),
								A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S売価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.S売価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 = (A_日別INOUT時間別ﾒﾆｭｰF.S原価金額 + WWK_A_日別INOUT時間別ﾒﾆｭｰF.S原価金額),
								A_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
								A_日別INOUT時間別ﾒﾆｭｰF.更新日付 = @varSysDate
								FROM A_日別INOUT時間別ﾒﾆｭｰF 
								INNER JOIN (
								SELECT  企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
										S数量,S売価金額,S数量*原価 AS S原価金額
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別INOUT時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU
									) AS WWK_A_日別INOUT時間別ﾒﾆｭｰF
									ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = WWK_A_日別INOUT時間別ﾒﾆｭｰF.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = WWK_A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @NewUriDate 
							
								IF @@error <> 0 GOTO Error_Proc

								--③-2 反映先データにないデータが存在する場合は登録
								-- 日別時間別ﾒﾆｭｰF
								INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
											企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
										    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
											S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
								SELECT      企業CD,店舗CD,@NewUriDate AS 売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
											ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価 AS O原価金額,
											S数量,S売価金額,S数量*原価 AS S原価金額,@UserID,@varSysDate
								FROM 
								(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.INOUT区分,M_MENU.売上時,M_MENU.売上分,M_MENU.ﾒﾆｭｰCD, 
							           	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
										CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
										CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
										CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
										CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 
											 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
										CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
											 ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
										O数量,O売価金額,S数量,S売価金額
						           	 FROM 
						           	(SELECT 
						                  	 A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日 AS 売上日,
											 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O数量) AS O数量,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.O売価金額) AS O売価金額,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S数量) AS S数量,
											 SUM(A_日別INOUT時間別ﾒﾆｭｰF.S売価金額) AS S売価金額,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA
											 FROM M_店舗 
											 LEFT JOIN A_日別INOUT時間別ﾒﾆｭｰF
										        ON M_店舗.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
											   AND M_店舗.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
											 INNER JOIN WAK_履歴F
													ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
													AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
													AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
													AND WAK_履歴F.新売上日 = @NewUriDate
													AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
													AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
													AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
											 LEFT JOIN M_店舗ﾒﾆｭｰ
											    ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
											   AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						  					   AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
						  					 WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
											 GROUP BY A_日別INOUT時間別ﾒﾆｭｰF.企業CD,
											 A_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
											 M_店舗.業態CD,
											 WAK_履歴F.新売上日,
											 A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上時,
											 A_日別INOUT時間別ﾒﾆｭｰF.売上分,
						                   	 A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN '' 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 
												  ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END ,
						                   	 CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.売価 
												  ELSE M_店舗ﾒﾆｭｰ.新売価 END,
						                     CASE WHEN 予約日 > @NewUriDate OR 終了日 < @NewUriDate THEN 0 
												  WHEN 新予約日 > @NewUriDate THEN M_店舗ﾒﾆｭｰ.原価 
												  ELSE M_店舗ﾒﾆｭｰ.新原価 END
											) AS M_MENU 
							         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
							            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
							           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
							           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
							         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
							            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
							           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
							           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
							         WHERE M_MENU.企業CD = @KigyoCd  
							           AND M_MENU.店舗CD = @TenpoCd) AS MENU	
				 					WHERE NOT EXISTS 
									(SELECT * FROM A_日別INOUT時間別ﾒﾆｭｰF 
									WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = MENU.企業CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = MENU.店舗CD
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = MENU.売上日
									AND A_日別INOUT時間別ﾒﾆｭｰF.INOUT区分 = MENU.INOUT区分
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上時 = MENU.売上時
									AND A_日別INOUT時間別ﾒﾆｭｰF.売上分 = MENU.売上分
									AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = MENU.ﾒﾆｭｰCD
									)			

								IF @@error <> 0 GOTO Error_Proc
							END

					IF @@error <> 0 GOTO Error_Proc

					END
				END
		END

	
	RETURN 0

/* エラー時処理 */
Error_Proc:
	
	RETURN 99

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

