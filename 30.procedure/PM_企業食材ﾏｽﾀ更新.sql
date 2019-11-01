if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_企業食材ﾏｽﾀ更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_企業食材ﾏｽﾀ更新]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE              PROCEDURE PM_企業食材ﾏｽﾀ更新
	@varMeisaiDataKigyo          varchar(200),		/* M_企業食材更新分 */
	@varKigyoMei		         varchar(50),					/* M_企業食材名称 */
	@varKigyoKanaMei             varchar(50),			/* M_企業食材カナ名称 */
	@varMeisaiDataKyuGyosya  varchar(100),				/* M_業者企業食材（旧）更新分 */
	@varMeisaiDataSinGyosya   varchar(100),       /* M_業者企業食材（新）更新分 */
	@intKousinPhase               int,					/* 更新フェイズ */
	@intProgId		         int,					/* プログラムID */
	@varUserID                       varchar(8)


AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PM_企業食材マスタ更新
//  版数	: 001
//  機能概要	:  M_企業食材・M_業者企業食材にデータ更新
//  引数	:　@varMeisaiDataKigyo 	
//		　@intKousinPhase		1→更新	2→削除 	3→登録	
//		　@intProgId			1→gmf220	2→gmf340
//		　@varYuzaID
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/07	 Ver 001 by 林田
//  更新履歴　: 2001/12/15	 Revision 1.1.0 相場品対応　by 山村
//  更新履歴　: 2002/03/14	 Revision 1.2.0 業者＊＊対応 By J.Yamaguchi
//  更新履歴　: 2002/03/29	 Revision 1.3.0 分類、名称が変わった場合は業者側に確認が立つように変更 By Yamamura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON


/*------------------*/
/*       定義       	     */
/*------------------*/

/* M_企業食材更新分 */

DECLARE @numKigyoCd	           numeric(8,0)				/* 企業CD */
DECLARE @numSyokuzaiCd	           varchar(13)				/* 食材コード */
DECLARE @numHanseihinKBN	 numeric(1,0)				/* 半製品区分 */
DECLARE @numDaibunruiCd	           numeric(4,0)				/* 大分類コード */
DECLARE @numTyubunruiCd	 numeric(4,0)				/* 中分類コード */
DECLARE @numHaisouBumonCd	 numeric(4,0)				/* 配送部門コード */
DECLARE @numTyoriTani	           numeric(4,0)				/* 調理単位コード */
DECLARE @numBairitu	           numeric(9,3)				/* 調理倍率 */
DECLARE @numHaiki		           numeric(5,1)				/* 廃棄率 */
DECLARE @numSiire	                     numeric(1,0)				/* 仕入区分 */
DECLARE @numKeihi	                     numeric(1,0)				/* 経費区分 */
DECLARE @numTanaban	           numeric(4,0)				/* 棚番コード */
DECLARE @numKyuID          	 numeric(12,0)			/* 旧食材ID */
DECLARE @numSinID          	 numeric(12,0)			/* 新食材ID */
DECLARE @varSiiresakiKaishibi        varchar(10)				/* 新仕入先開始日 */
DECLARE @numZaiko          	 numeric(4,0)				/* 在庫単位 */
DECLARE @numHattyu          	 numeric(4,0)				/* 発注単位 */
DECLARE @numIrisu	          	 numeric(9,3)				/* 本部入数 */
DECLARE @numHurikae          	 numeric(10,2)			/* 振替単価 */

/* M_業者企業食材更新分 */

DECLARE @varKaishibi	           varchar(10)				/* 新単価開始日 */
DECLARE @numHonbuBa	           numeric(10,2)			/* 本部売価 */
DECLARE @numHonbuSinBa	           numeric(10,2)			/* 本部新売価 */
DECLARE @numTenpoBa	           numeric(10,2)			/* 店舗売価 */
DECLARE @numTenpoSinBa	           numeric(10,2)			/* 店舗新売価 */
DECLARE @numKigyoKousin	           int					/* 企業更新ﾌﾗｸﾞ */
DECLARE @numNewSoubaKbn	           int					/* 新相場品区分 */
DECLARE @numOldSoubaKbn	           int					/* 相場品区分 */
-- Rev 1.2.0 START By J.Yamaguchi --
DECLARE @numTankaTani	         numeric(4,0)			/* 単価単位 */
DECLARE @monIrisu	         		 numeric(9,3)					  /* 発注入数 */
DECLARE @numHatTani	         	 numeric(4,0)			/* 発注単位 */
DECLARE @numZeiKbn	         	 int			/* 消費税区分 */
-- Rev 1.2.0 END --




/* その他 */

DECLARE @numChkCd	 	 numeric(8,0)				/* 存在チェック用CD */
DECLARE @varSysDate                  varchar(19)				/* ｼｽﾃﾑ日付 */
DECLARE @numStart	           int					/* カウンター */
DECLARE @numChkCdKyu	 	 numeric(8,0)				/* 存在チェック用CD(旧食材ID) */
DECLARE @numChkCdSin	 	 numeric(8,0)				/* 存在チェック用CD(新食材ID) */

/*------------------*/
/*       処理      	    */
/*------------------*/

SET @numStart = 1

SET @numKigyoCd	          = CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart,8))			/* 企業CD */
SET @numSyokuzaiCd	= CONVERT(varchar,LTRIM(SUBSTRING(@varMeisaiDataKigyo,@numStart+8,13)))		/* 食材コード */
SET @numHanseihinKBN	= CONVERT(int,SUBSTRING(@varMeisaiDataKigyo,@numStart+21,1))			/* 半製品区分 */
SET @numDaibunruiCd	= CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+22,4))		/* 大分類コード */
SET @numTyubunruiCd	= CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+26,4))		/* 中分類コード */
SET @numHaisouBumonCd	= CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+30,4))		/* 配送部門コード */
SET @numTyoriTani	          = CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+34,4))		/* 調理単位コード */
SET @numBairitu	          = CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+38,10))		/* 調理倍率 */
SET @numHaiki	          = CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+48,4))		/* 廃棄率 */
SET @numSiire	          = CONVERT(int,SUBSTRING(@varMeisaiDataKigyo,@numStart+52,1))			/* 仕入区分 */
SET @numKeihi	          = CONVERT(int,SUBSTRING(@varMeisaiDataKigyo,@numStart+53,1))			/* 経費区分 */
SET @numTanaban	          = CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+54,4))		/* 棚番コード */
SET @numKyuID                 = CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+58,12))		/* 旧食材ID */
SET @numSinID                  = CONVERT(numeric,SUBSTRING(@varMeisaiDataKigyo,@numStart+70,12))		/* 新食材ID */
SET @varSiiresakiKaishibi    = CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+82,10))		/* 新仕入先開始日 */
SET @numZaiko		= CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+92,4))		/* 在庫単位 */
SET @numHattyu		= CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+96,4))		/* 発注単位 */
SET @numIrisu		= CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+100,10))		/* 本部入数 */
SET @numHurikae		= CONVERT(varchar,SUBSTRING(@varMeisaiDataKigyo,@numStart+110,11))		/* 振替単価 */
SET @varSysDate               = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

/* M_企業食材存在ﾁｪｯｸ */

SET @numChkCd = NULL
SELECT 
	@numChkCd   = 企業CD
FROM 
	M_企業食材 

WHERE 
	企業CD    = @numKigyoCd
	 AND 企業食材CD = @numSyokuzaiCd


/* M_業者企業食材(旧)存在ﾁｪｯｸ */
SET @numChkCdKyu = NULL
SELECT 
	@numChkCdKyu  = 企業CD
FROM 
	M_業者企業食材
WHERE 企業CD        = @numKigyoCd
    AND 食材ID          = @numKyuID


/* M_業者企業食材(新)存在ﾁｪｯｸ */
SET @numChkCdSin = NULL
SELECT 
	@numChkCdSin      = 企業CD 
FROM 
	M_業者企業食材
WHERE 企業CD      = @numKigyoCd
    AND 食材ID       = @numSinID


IF @numChkCd IS NULL 
	BEGIN

	IF (@intProgId=2) AND (@intKousinPhase = 3)
	
		BEGIN			
	
		BEGIN TRANSACTION	/* トランザクション */	
		
		INSERT INTO M_企業食材
			 ( 企業CD, 
			   企業食材CD, 
			   企業食材名称, 
			   企業食材ｶﾅ名称, 
			   半製品区分, 
			   大分類CD, 
			   中分類CD, 
			   配送部門CD, 
			   調理単位CD, 
			   調理倍率, 
			   廃棄率, 
			   仕入区分, 
			   経費区分, 
			   棚番CD, 
			   旧食材ID, 
			   新食材ID, 
			   新仕入先開始日, 
			   本部在庫単位, 
			   本部発注単位, 
			   本部入数, 
			   振替単価, 
			   ﾕｰｻﾞID, 
			   更新日付)
		VALUES	
			   (@numKigyoCd,
		             @numSyokuzaiCd,
			   @varKigyoMei,
			   @varKigyoKanaMei,  
			   @numHanseihinKBN,
			   @numDaibunruiCd,
			   @numTyubunruiCd,
			   @numHaisouBumonCd,
			   @numTyoriTani,
			   @numBairitu,
			   @numHaiki,
			   @numSiire,
			   @numKeihi,
			   @numTanaban,
			   @numKyuID,
			   @numSinID,
			   @varSiiresakiKaishibi,
			   @numZaiko,
			   @numHattyu,
			   @numIrisu,
			   @numHurikae,
			   @varUserID,
			   @varSysDate)

		IF @@error <> 0 GOTO Error_RollBack

		/* M_業者食材マスタ(旧)更新 */	
		
		SET @numStart = 1
		
		SET @varKaishibi	          =CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart,10))			/* 新単価開始日 */
		SET @numHonbuBa	          =CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+10,11))		/* 本部売価 */
		SET @numHonbuSinBa	=CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+21,11))		/* 本部新売価 */
		SET @numTenpoBa	          =CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+32,11))		/* 店舗売価 */
		SET @numTenpoSinBa	=CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+43,11))		/* 店舗新売価 */
		SET @numKigyoKousin	=CONVERT(int,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+54,1))			/* 企業更新ﾌﾗｸﾞ */
		SET @numOldSoubaKbn	=CONVERT(int,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+55,1))			/* 相場品区分 */
-- Rev 1.2.0 START By J.Yamaguchi --
		SET @numTankaTani	= CONVERT(numeric,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+56,4))		/* 単価単位 */
		SET @monIrisu		= CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+60,10))			/* 発注入数 */
		SET @numHatTani		= CONVERT(numeric,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+70,4))		/* 発注単位 */
		SET @numZeiKbn		= CONVERT(int,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+74,1))		/* 消費税区分 */
-- Rev 1.2.0 END --
		
		IF @numChkCdKyu IS NOT NULL 
		
			BEGIN
		
				UPDATE 
					M_業者企業食材 
				SET 
					新単価開始日       = @varKaishibi, 
					本部旧売価          = @numHonbuBa, 
					本部新売価          = @numHonbuSinBa, 
					店舗旧売価          = @numTenpoBa, 
					店舗新売価          = @numTenpoSinBa,
					相場品区分          = @numOldSoubaKbn,
					企業更新ﾌﾗｸﾞ       =@numKigyoKousin,
					企業反映ﾕｰｻﾞID     = @varUserID, 
					企業反映日付       = @varSysDate,
-- Rev 1.2.0 START By J.Yamaguchi --
					単価単位           = @numTankaTani,
					発注入数           = @monIrisu,
					発注単位           = @numHatTani,
					消費税区分           = @numZeiKbn	
-- Rev 1.2.0 END --
				WHERE 企業CD        = @numKigyoCd
				 AND 食材ID            = @numKyuID
		
		
				IF @@error <> 0 GOTO Error_RollBack
		
			END		

		COMMIT TRANSACTION		/* コミット */

		RETURN 300

		END

	ELSE

		BEGIN		
	
		RETURN 100

		END

	END


BEGIN TRANSACTION	/* トランザクション */

IF @intKousinPhase = 2

/* M_企業食材削除 */


	BEGIN

		DELETE 
		FROM M_企業食材
		WHERE 企業CD    = @numKigyoCd
		 AND 企業食材CD = @numSyokuzaiCd

		IF @@error <> 0 GOTO Error_RollBack
		COMMIT TRANSACTION		/* コミット */
		RETURN 200

	END

ELSE

/* M_企業食材更新 */

	BEGIN

		UPDATE 
			M_企業食材 
		SET 
			企業食材名称    = @varKigyoMei, 
			企業食材ｶﾅ名称 = @varKigyoKanaMei, 
			半製品区分        = @numHanseihinKBN, 
			大分類CD          = @numDaibunruiCd, 
			中分類CD          = @numTyubunruiCd, 
			配送部門CD       = @numHaisouBumonCd, 
			調理単位CD       = @numTyoriTani, 
			調理倍率	    = @numBairitu, 
			廃棄率              = @numHaiki, 
			仕入区分           = @numSiire, 
			経費区分           = @numKeihi, 
			棚番CD             = @numTanaban,
			旧食材ID            = @numKyuID,
			新食材ID            = @numSinID,
			新仕入先開始日  = @varSiiresakiKaishibi,
			本部在庫単位     = @numZaiko,
			本部発注単位     = @numHattyu,
			本部入数           = @numIrisu,
			振替単価           = @numHurikae,
			ﾕｰｻﾞID               = @varUserID, 
			更新日付            = @varSysDate

 		 WHERE 企業CD             = @numKigyoCd
		 AND 企業食材CD          = @numSyokuzaiCd

	IF @@error <> 0 GOTO Error_RollBack

	
	/* GMF220からきたときのみ旧食材IDの業者食材マスタを更新する */
	
	IF (@intProgId=1) AND (@intKousinPhase =1)

		BEGIN

			/* M_業者食材マスタ(旧)更新 */	
			
			SET @numStart = 1
			
			SET @varKaishibi	          =CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart,10))			/* 新単価開始日 */
			SET @numHonbuBa	          =CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+10,11))		/* 本部売価 */
			SET @numHonbuSinBa	=CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+21,11))		/* 本部新売価 */
			SET @numTenpoBa	          =CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+32,11))		/* 店舗売価 */
			SET @numTenpoSinBa	=CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+43,11))		/* 店舗新売価 */
			SET @numKigyoKousin	=CONVERT(int,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+54,1))			/* 企業更新ﾌﾗｸﾞ */
			SET @numOldSoubaKbn	=CONVERT(int,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+55,1))			/* 相場品区分 */
-- Rev 1.2.0 START By J.Yamaguchi --
			SET @numTankaTani	= CONVERT(numeric,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+56,4))		/* 単価単位 */
			SET @monIrisu			= CONVERT(varchar,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+60,10))			/* 発注入数 */
			SET @numHatTani		= CONVERT(numeric,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+70,4))		/* 発注単位 */
			SET @numZeiKbn		= CONVERT(int,SUBSTRING(@varMeisaiDataKyuGyosya,@numStart+74,1))		/* 消費税区分 */
-- Rev 1.2.0 END --
			IF @numChkCdKyu IS NOT NULL 

				BEGIN
			
					UPDATE 
						M_業者企業食材 
					SET 
						新単価開始日       = @varKaishibi, 
						本部旧売価          = @numHonbuBa, 
						本部新売価          = @numHonbuSinBa, 
						店舗旧売価          = @numTenpoBa, 
						店舗新売価          = @numTenpoSinBa,
						相場品区分          = @numOldSoubaKbn,
						企業更新ﾌﾗｸﾞ       =@numKigyoKousin,
						企業反映ﾕｰｻﾞID    = @varUserID, 
						企業反映日付       = @varSysDate,
-- Rev 1.2.0 START By J.Yamaguchi --
						単価単位           = @numTankaTani,
						発注入数           = @monIrisu,
						発注単位           = @numHatTani,
						消費税区分           = @numZeiKbn,	
						物流区分			= 業者物流区分,	
						発注区分			= 業者発注区分,	
						新二次店開始日		= 業者新二次店開始日,	
						二次店仕入先CD		= 業者二次店仕入先CD,	
						新二次店仕入先CD	= 業者新二次店仕入先CD	
-- Rev 1.2.0 END --			
					WHERE 企業CD        = @numKigyoCd
					 AND 食材ID            = @numKyuID
			
			
					IF @@error <> 0 GOTO Error_RollBack
			
				END		

		END
		

	/* M_業者食材マスタ(新)更新 */	
	
	SET @numStart = 1
	
	SET @varKaishibi	          = CONVERT(varchar,SUBSTRING(@varMeisaiDataSinGyosya,@numStart,10))			/* 新単価開始日 */
	SET @numHonbuBa	          = CONVERT(varchar,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+10,11))		/* 本部売価 */
	SET @numHonbuSinBa	= CONVERT(varchar,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+21,11))		/* 本部新売価 */
	SET @numTenpoBa	          = CONVERT(varchar,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+32,11))		/* 店舗売価 */
	SET @numTenpoSinBa	= CONVERT(varchar,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+43,11))		/* 店舗新売価 */
	SET @numKigyoKousin	=CONVERT(int,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+54,1))			/* 企業更新ﾌﾗｸﾞ */
	SET @numNewSoubaKbn	=CONVERT(int,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+55,1))			/* 新相場品区分 */
-- Rev 1.2.0 START By J.Yamaguchi --
	SET @numTankaTani	= CONVERT(numeric,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+56,4))		/* 単価単位 */
	SET @monIrisu		= CONVERT(varchar,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+60,10))			/* 発注入数 */
	SET @numHatTani		= CONVERT(numeric,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+70,4))		/* 発注単位 */
	SET @numZeiKbn		= CONVERT(int,SUBSTRING(@varMeisaiDataSinGyosya,@numStart+74,1))		/* 消費税区分 */
-- Rev 1.2.0 END --
	IF @numChkCdSin IS NOT NULL 
	
		BEGIN
	
			UPDATE 
				M_業者企業食材 
			SET 
				新単価開始日       = @varKaishibi, 
				本部旧売価          = @numHonbuBa, 
				本部新売価          = @numHonbuSinBa, 
				店舗旧売価          = @numTenpoBa, 
				店舗新売価          = @numTenpoSinBa,
				相場品区分          = @numNewSoubaKbn,
				企業更新ﾌﾗｸﾞ       =@numKigyoKousin,
				企業反映ﾕｰｻﾞID    = @varUserID, 
				企業反映日付       = @varSysDate,
-- Rev 1.2.0 START By J.Yamaguchi --
				単価単位           = @numTankaTani,
				発注入数           = @monIrisu,
				発注単位           = @numHatTani,
				消費税区分           = @numZeiKbn,
				物流区分			= 業者物流区分,	
				発注区分			= 業者発注区分,	
				新二次店開始日		= 業者新二次店開始日,	
				二次店仕入先CD		= 業者二次店仕入先CD,	
				新二次店仕入先CD	= 業者新二次店仕入先CD	
-- Rev 1.2.0 END --	
			WHERE 企業CD        = @numKigyoCd
			 AND 食材ID            = @numSinID
	
			IF @@error <> 0 GOTO Error_RollBack
	
		END


		UPDATE M_業者企業食材 SET
			     企業更新ﾌﾗｸﾞ = 1 
			  	,企業反映ﾕｰｻﾞID = @varUserID
				,企業反映日付 = @varSysDate
			    FROM M_業者企業食材 INNER JOIN M_企業食材 ON 
				M_業者企業食材.食材ID = M_企業食材.新食材ID OR 
				M_業者企業食材.食材ID = M_企業食材.旧食材ID 
				INNER JOIN VM_企業仕入先 ON 
			    M_業者企業食材.企業CD = VM_企業仕入先.企業CD 
				AND M_業者企業食材.業者CD = VM_企業仕入先.仕入先CD 
				WHERE (M_企業食材.大分類CD <> M_業者企業食材.大分類CD 
				OR M_企業食材.中分類CD <> M_業者企業食材.中分類CD 
				OR M_企業食材.企業食材名称 <> M_業者企業食材.企業食材名称 
				OR M_企業食材.企業食材ｶﾅ名称 <> M_業者企業食材.企業食材ｶﾅ名称) 
				AND M_企業食材.企業CD = @numKigyoCd
				AND M_企業食材.企業食材CD = @numSyokuzaiCd
				AND VM_企業仕入先.業者委任ﾌﾗｸﾞ = 1

		IF @@error <> 0 GOTO Error_RollBack

END


	COMMIT TRANSACTION		/* コミット */
	RETURN 0


/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN @@error
















GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

