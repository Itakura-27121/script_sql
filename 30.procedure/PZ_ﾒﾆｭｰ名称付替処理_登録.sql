if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_ﾒﾆｭｰ名称付替処理_登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_ﾒﾆｭｰ名称付替処理_登録]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_ﾒﾆｭｰ名称付替処理_登録
	@KigyoCd 							numeric(8,0),		/* 企業CD */
	@TenpoCd 							numeric(4,0),		/* 店舗CD */
	@OldUriDate 						varchar(10),		/* 旧売上日 */
	@NewUriDate 						varchar(10),		/* 新売上日 */
	@UpdFlg		 						int,				/* 更新ﾌﾗｸﾞ(0:営業日確定,1:売上日更新) */
	@numcMenuKbn						numeric(1,0)		/* メニュー設定区分 */
	
/*◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆
		ﾕｰｻﾞID、更新日付を渡すか否か	
◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆◆*/

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_ﾒﾆｭｰ名称付替処理_登録
//  機能概要  : 新売上日にﾒﾆｭｰを再設定して登録
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError)
//  備考      : 
//  更新履歴  : Rev 13.3.28 新規作成 by 高木
//            : Rev 16.12.27 No.16_063 TECPOSでメニュー設定区分正常化対応(s-3) 引数にﾒﾆｭｰ設定区分を追加 by 佐藤
//            : Rev 18.7.12  No.18_034 売上データダウンロード項目追加の件②(s-853) by 八太
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------*/
/*  変数定義  */
/*------------*/
DECLARE @intError			int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @numChkData			numeric(8,0)	/* ﾃﾞｰﾀ存在ﾁｪｯｸ用 */

    
	IF @numcMenuKbn = 0
	-- ﾒﾆｭｰ付替無 ﾛｰｶﾙ優先
		BEGIN
		
		IF @UpdFlg = 0 
		-- 営業日確定
			BEGIN

			-- 日別ﾒﾆｭｰF
			INSERT INTO A_日別ﾒﾆｭｰF
			    SELECT 企業CD, 店舗CD, @NewUriDate,
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
			           数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
			      FROM AK_日別ﾒﾆｭｰF
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate
			
			IF @@error <> 0 GOTO Error_Proc

			-- 日別時間別ﾒﾆｭｰF
			INSERT INTO A_日別時間別ﾒﾆｭｰF
			    SELECT 企業CD, 店舗CD, @NewUriDate, 売上時, 売上分,
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
			           売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, 
					   ﾕｰｻﾞID, 更新日付
			      FROM AK_日別時間別ﾒﾆｭｰF
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate
			
			IF @@error <> 0 GOTO Error_Proc

			-- 日別ﾒﾆｭｰﾌﾘｰ集計F
			INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F
			    SELECT 企業CD, 店舗CD, @NewUriDate, 
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, 
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
			           数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
			      FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate
			
			IF @@error <> 0 GOTO Error_Proc

			-- 日別INOUTﾒﾆｭｰF
			INSERT INTO A_日別INOUTﾒﾆｭｰF
			    SELECT 企業CD, 店舗CD, @NewUriDate, INOUT区分,
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
			           数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
			      FROM AK_日別INOUTﾒﾆｭｰF
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate
			
			IF @@error <> 0 GOTO Error_Proc

			-- 日別INOUT時間別ﾒﾆｭｰF
			INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF
			    SELECT 企業CD, 店舗CD, @NewUriDate, INOUT区分, 売上時, 売上分,
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
			           売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, 
					   ﾕｰｻﾞID, 更新日付
			      FROM AK_日別INOUT時間別ﾒﾆｭｰF
			     WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate
			
			IF @@error <> 0 GOTO Error_Proc

			END
		ELSE
		-- 売上日更新
			BEGIN

			-- 日別ﾒﾆｭｰF
			UPDATE A_日別ﾒﾆｭｰF SET 売上日 = @NewUriDate
			 WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate

			IF @@error <> 0 GOTO Error_Proc

			-- 日別時間別ﾒﾆｭｰF
			UPDATE A_日別時間別ﾒﾆｭｰF SET 売上日 = @NewUriDate
			 WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate

			IF @@error <> 0 GOTO Error_Proc

			-- 日別ﾒﾆｭｰﾌﾘｰ集計F
			UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET 売上日 = @NewUriDate
			 WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate

			IF @@error <> 0 GOTO Error_Proc

			-- 日別INOUTﾒﾆｭｰF
			UPDATE A_日別INOUTﾒﾆｭｰF SET 売上日 = @NewUriDate
			 WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate

			IF @@error <> 0 GOTO Error_Proc

			-- 日別INOUT時間別ﾒﾆｭｰF
			UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET 売上日 = @NewUriDate
			 WHERE 企業CD = @KigyoCd AND 店舗CD = @TenpoCd AND 売上日 = @OldUriDate

			IF @@error <> 0 GOTO Error_Proc

			END
		END
	ELSE
	--ﾒﾆｭｰ付替有 ｻｰﾊﾞｰ優先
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
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				IF  @numChkData IS NULL 
					BEGIN
					
					-- 日別ﾒﾆｭｰF
					INSERT INTO A_日別ﾒﾆｭｰF (
							企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  企業CD,店舗CD,@NewUriDate,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
						    数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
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
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別ﾒﾆｭｰF.店舗CD,
									 AK_日別ﾒﾆｭｰF.売上日,
				                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別ﾒﾆｭｰF.数量,
									 AK_日別ﾒﾆｭｰF.売価金額,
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
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別時間別ﾒﾆｭｰF
					INSERT INTO A_日別時間別ﾒﾆｭｰF (
							企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
						    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
						    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  企業CD,店舗CD,@NewUriDate,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
						    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
							S数量,S売価金額,S数量*原価,ﾕｰｻﾞID,更新日付 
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
							O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 AK_日別時間別ﾒﾆｭｰF.売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別時間別ﾒﾆｭｰF.O数量,
									 AK_日別時間別ﾒﾆｭｰF.O売価金額,
									 AK_日別時間別ﾒﾆｭｰF.S数量,
									 AK_日別時間別ﾒﾆｭｰF.S売価金額,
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
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別時間別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別時間別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別ﾒﾆｭｰﾌﾘｰ集計F
					INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
							企業CD, 店舗CD, 売上日, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
							数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
					) 
					SELECT 
							企業CD, 店舗CD, @NewUriDate, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
							数量, 売価, 原価, 売価金額, 
							原価 * 数量 AS 原価金額,
							ﾕｰｻﾞID, 更新日付
					FROM (
						SELECT 
								M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
								CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
								CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
								CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
								CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
								CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
								CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
								CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' 
									   ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
								数量, 売価金額, 原価金額, M_MENU.ﾕｰｻﾞID, M_MENU.更新日付 
						FROM (
							SELECT 
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
								M_店舗.業態CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.原価金額,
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
								     ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付
							FROM M_店舗 
								LEFT JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F 
								  ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
								 AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
								LEFT JOIN M_ﾒﾆｭｰ
								  ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								 AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
								 AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD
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
						  AND M_MENU.売上日 = @OldUriDate
					) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUTﾒﾆｭｰF
					INSERT INTO A_日別INOUTﾒﾆｭｰF (
							企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  企業CD,店舗CD,@NewUriDate,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
						    数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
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
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別INOUTﾒﾆｭｰF.店舗CD,
									 AK_日別INOUTﾒﾆｭｰF.売上日,
									 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
				                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別INOUTﾒﾆｭｰF.数量,
									 AK_日別INOUTﾒﾆｭｰF.売価金額,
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
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別INOUTﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別INOUTﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUT時間別ﾒﾆｭｰF
					INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
							企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
						    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
						    S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  企業CD,店舗CD,@NewUriDate,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
						    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
							S数量,S売価金額,S数量*原価,ﾕｰｻﾞID,更新日付 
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
							O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
									 AK_日別INOUT時間別ﾒﾆｭｰF.売上日,
									 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
									 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
									 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別INOUT時間別ﾒﾆｭｰF.O数量,
									 AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額,
									 AK_日別INOUT時間別ﾒﾆｭｰF.S数量,
									 AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額,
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
										  ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別INOUT時間別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					END
				ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
					BEGIN

					-- 日別ﾒﾆｭｰF
					INSERT INTO A_日別ﾒﾆｭｰF (
								企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT      企業CD,店舗CD,@NewUriDate,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
								数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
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
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別ﾒﾆｭｰF.企業CD,
									 AK_日別ﾒﾆｭｰF.店舗CD,
									 M_店舗.業態CD,
									 AK_日別ﾒﾆｭｰF.売上日,
				                   	 AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別ﾒﾆｭｰF.数量,
									 AK_日別ﾒﾆｭｰF.売価金額,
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
										  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_店舗ﾒﾆｭｰ
									    ON AK_日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
									   AND AK_日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  					   AND AK_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別時間別ﾒﾆｭｰF
					INSERT INTO A_日別時間別ﾒﾆｭｰF (
								企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
							    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
								S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT      企業CD,店舗CD,@NewUriDate,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
								S数量,S売価金額,S数量*原価,ﾕｰｻﾞID,更新日付 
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
							O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別時間別ﾒﾆｭｰF.企業CD,
									 AK_日別時間別ﾒﾆｭｰF.店舗CD,
									 M_店舗.業態CD,
									 AK_日別時間別ﾒﾆｭｰF.売上日,
									 AK_日別時間別ﾒﾆｭｰF.売上時,
									 AK_日別時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別時間別ﾒﾆｭｰF.O数量,
									 AK_日別時間別ﾒﾆｭｰF.O売価金額,
									 AK_日別時間別ﾒﾆｭｰF.S数量,
									 AK_日別時間別ﾒﾆｭｰF.S売価金額,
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
										  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別時間別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別時間別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_店舗ﾒﾆｭｰ
									    ON AK_日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
									   AND AK_日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  					   AND AK_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別ﾒﾆｭｰﾌﾘｰ集計F
					INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F (
							企業CD, 店舗CD, 売上日, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
							数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
					) 
					SELECT 
							企業CD, 店舗CD, @NewUriDate, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, 
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
							数量, 売価, 原価, 売価金額, 
							原価 * 数量 AS 原価金額,
							ﾕｰｻﾞID, 更新日付
					FROM (
						SELECT 
							M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD,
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
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称, 
							数量, 売価金額, M_MENU.ﾕｰｻﾞID, M_MENU.更新日付 
						FROM (
							SELECT 
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								M_店舗.業態CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.数量,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額,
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
								     ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID,
								AK_日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付
							FROM M_店舗 
								LEFT JOIN AK_日別ﾒﾆｭｰﾌﾘｰ集計F 
								  ON M_店舗.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
								 AND M_店舗.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
								LEFT JOIN M_店舗ﾒﾆｭｰ
								  ON AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								 AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							   AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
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
						  AND M_MENU.売上日 = @OldUriDate
					) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUTﾒﾆｭｰF
					INSERT INTO A_日別INOUTﾒﾆｭｰF (
								企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							    数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT      企業CD,店舗CD,@NewUriDate,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
								数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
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
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別INOUTﾒﾆｭｰF.企業CD,
									 AK_日別INOUTﾒﾆｭｰF.店舗CD,
									 M_店舗.業態CD,
									 AK_日別INOUTﾒﾆｭｰF.売上日,
									 AK_日別INOUTﾒﾆｭｰF.INOUT区分,
				                   	 AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別INOUTﾒﾆｭｰF.数量,
									 AK_日別INOUTﾒﾆｭｰF.売価金額,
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
										  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別INOUTﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別INOUTﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_店舗ﾒﾆｭｰ
									    ON AK_日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
									   AND AK_日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  					   AND AK_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUT時間別ﾒﾆｭｰF
					INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (
								企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
							    ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,
								S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT      企業CD,店舗CD,@NewUriDate,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O数量*原価,
								S数量,S売価金額,S数量*原価,ﾕｰｻﾞID,更新日付 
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
							O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 AK_日別INOUT時間別ﾒﾆｭｰF.企業CD,
									 AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD,
									 M_店舗.業態CD,
									 AK_日別INOUT時間別ﾒﾆｭｰF.売上日,
									 AK_日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
									 AK_日別INOUT時間別ﾒﾆｭｰF.売上時,
									 AK_日別INOUT時間別ﾒﾆｭｰF.売上分,
				                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 AK_日別INOUT時間別ﾒﾆｭｰF.O数量,
									 AK_日別INOUT時間別ﾒﾆｭｰF.O売価金額,
									 AK_日別INOUT時間別ﾒﾆｭｰF.S数量,
									 AK_日別INOUT時間別ﾒﾆｭｰF.S売価金額,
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
										  ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
				                   	 AK_日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     AK_日別INOUT時間別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN AK_日別INOUT時間別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_店舗ﾒﾆｭｰ
									    ON AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
									   AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  					   AND AK_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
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
						   AND M_MENU.売上日 = @OldUriDate) AS MENU

					IF @@error <> 0 GOTO Error_Proc

					END
				END
			ELSE
			-- 売上日変更
				BEGIN
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				IF  @numChkData IS NULL 
					BEGIN
					
					-- 日別ﾒﾆｭｰF
					UPDATE A_日別ﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							原価金額 = ISNULL(M_MENU.GENKA,0)*数量
	           	 	FROM A_日別ﾒﾆｭｰF 
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
						ON A_日別ﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別ﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd
			           AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別ﾒﾆｭｰF.売上日 = @OldUriDate
 
					IF @@error <> 0 GOTO Error_Proc

					-- 日別時間別ﾒﾆｭｰF
					UPDATE A_日別時間別ﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							O原価金額 = ISNULL(M_MENU.GENKA,0)*O数量,
							S原価金額 = ISNULL(M_MENU.GENKA,0)*S数量
	           	 	FROM A_日別時間別ﾒﾆｭｰF 
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
			         	ON A_日別時間別ﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別時間別ﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd 
			           AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別時間別ﾒﾆｭｰF.売上日 = @OldUriDate
 
					IF @@error <> 0 GOTO Error_Proc

					-- 日別ﾒﾆｭｰﾌﾘｰ集計F
					UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET
							売上日 = @NewUriDate,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							原価金額 = ISNULL(M_MENU.GENKA,0)*数量
					FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F 
						LEFT JOIN (
							SELECT 
								M_店舗.企業CD,
								M_店舗.店舗CD,
								M_店舗.業態CD,
								M_ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								LEFT JOIN M_ﾒﾆｭｰ
								  ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								 AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
							WHERE M_店舗.企業CD = @KigyoCd  
							   AND M_店舗.店舗CD = @TenpoCd
						) AS M_MENU 
						  ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_MENU.企業CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_MENU.店舗CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
						LEFT JOIN M_ﾒﾆｭｰ部門 
						  ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
						 AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
						 AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
						LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
						  ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
						  AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
						  AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
					WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
					  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
					  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @OldUriDate

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUTﾒﾆｭｰF
					UPDATE A_日別INOUTﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							原価金額 = ISNULL(M_MENU.GENKA,0)*数量
	           	 	FROM A_日別INOUTﾒﾆｭｰF 
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
						ON A_日別INOUTﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別INOUTﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
			           AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別INOUTﾒﾆｭｰF.売上日 = @OldUriDate
 
					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUT時間別ﾒﾆｭｰF
					UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							O原価金額 = ISNULL(M_MENU.GENKA,0)*O数量,
							S原価金額 = ISNULL(M_MENU.GENKA,0)*S数量
	           	 	FROM A_日別INOUT時間別ﾒﾆｭｰF 
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
			         	ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd 
			           AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @OldUriDate
 
					IF @@error <> 0 GOTO Error_Proc

					END
				ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
					BEGIN

					-- 日別ﾒﾆｭｰF
					UPDATE A_日別ﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							原価金額 = ISNULL(M_MENU.GENKA,0)*数量
	           	 	FROM A_日別ﾒﾆｭｰF
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND M_店舗.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
						ON A_日別ﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別ﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd
			           AND A_日別ﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別ﾒﾆｭｰF.売上日 = @OldUriDate

					IF @@error <> 0 GOTO Error_Proc

					-- 日別時間別ﾒﾆｭｰF
					UPDATE A_日別時間別ﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							O原価金額 = ISNULL(M_MENU.GENKA,0)*O数量,
							S原価金額 = ISNULL(M_MENU.GENKA,0)*S数量
	           	 	FROM A_日別時間別ﾒﾆｭｰF 
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND M_店舗.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
			         	ON A_日別時間別ﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別時間別ﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd 
			           AND A_日別時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別時間別ﾒﾆｭｰF.売上日 = @OldUriDate

					IF @@error <> 0 GOTO Error_Proc

					-- 日別ﾒﾆｭｰﾌﾘｰ集計F
					UPDATE A_日別ﾒﾆｭｰﾌﾘｰ集計F SET
						売上日 = @NewUriDate,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
						ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
						ﾒﾆｭｰ部門名称 = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
						ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
						売価 = ISNULL(M_MENU.BAIKA,0),
						原価 = ISNULL(M_MENU.GENKA,0),
						原価金額 = ISNULL(M_MENU.GENKA,0)*数量
					FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
						LEFT JOIN (
							SELECT 
								M_店舗.企業CD,
								M_店舗.店舗CD,
								M_店舗.業態CD,
								M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
							FROM M_店舗 LEFT JOIN M_店舗ﾒﾆｭｰ
							  ON M_店舗.企業CD = M_店舗ﾒﾆｭｰ.企業CD
							 AND M_店舗.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
							WHERE M_店舗.企業CD = @KigyoCd  
						    AND M_店舗.店舗CD = @TenpoCd
						) AS M_MENU 
						  ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_MENU.企業CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_MENU.店舗CD
						 AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
						LEFT JOIN M_店舗ﾒﾆｭｰ部門 
						  ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
						 AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
						 AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
						LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
						  ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
						 AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
						 AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
					WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
					  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @TenpoCd
					  AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @OldUriDate

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUTﾒﾆｭｰF
					UPDATE A_日別INOUTﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							原価金額 = ISNULL(M_MENU.GENKA,0)*数量
	           	 	FROM A_日別INOUTﾒﾆｭｰF
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND M_店舗.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
						ON A_日別INOUTﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別INOUTﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
			           AND A_日別INOUTﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別INOUTﾒﾆｭｰF.売上日 = @OldUriDate

					IF @@error <> 0 GOTO Error_Proc

					-- 日別INOUT時間別ﾒﾆｭｰF
					UPDATE A_日別INOUT時間別ﾒﾆｭｰF SET
							売上日 = @NewUriDate,
						    ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,0),
							ﾒﾆｭｰ部門CD = ISNULL(M_MENU.BUMON_CD,0),
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = ISNULL(M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,''),
							ﾒﾆｭｰ部門名称 = ISNULL(M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称,''),
							ﾒﾆｭｰ名称 = ISNULL(M_MENU.MENU_NM,''),
							売価 = ISNULL(M_MENU.BAIKA,0),
							原価 = ISNULL(M_MENU.GENKA,0),
							O原価金額 = ISNULL(M_MENU.GENKA,0)*O数量,
							S原価金額 = ISNULL(M_MENU.GENKA,0)*S数量
	           	 	FROM A_日別INOUT時間別ﾒﾆｭｰF 
					LEFT JOIN
		           		(SELECT 
		                   	 M_店舗.企業CD,
		                   	 M_店舗.店舗CD,
		                   	 M_店舗.業態CD,
		                   	 M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD,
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
								 FROM M_店舗 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND M_店舗.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
						         WHERE M_店舗.企業CD = @KigyoCd  
						           AND M_店舗.店舗CD = @TenpoCd) AS M_MENU 
			         	ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = M_MENU.企業CD
			           AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_MENU.店舗CD
			           AND A_日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_MENU.ﾒﾆｭｰCD
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd 
			           AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @TenpoCd
					   AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @OldUriDate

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

