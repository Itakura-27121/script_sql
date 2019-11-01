if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業報告]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業報告]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE   PROCEDURE PA_営業報告
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varSysDate varchar(19)			/* 作成日時 */
	,@intKigyoCd int				/* 企業ｺｰﾄﾞ */
	,@intSeisan int				/* 清算ﾌﾗｸﾞ */
	,@varMeisaiDataTenpo varchar(2000)		/* 店舗ﾃﾞｰﾀ */
	,@intTenpoCnt int				/* 店舗ｶｳﾝﾄ */
	,@varMeisaiDataJikan varchar(1500)	/* 時間帯ﾃﾞｰﾀ */
	,@intJikantaiCount int			/* 時間帯ｶｳﾝﾄ */
	,@varUriageFrom varchar(10)		/* 売上日From */
	,@varUriageTo varchar(10)			/* 売上日To */
	,@varUriageRuiFrom varchar(10)		/* 売上日累計From */
	,@varUriageRuiTo varchar(10)		/* 売上日累計To */
	,@intGoukei int				/* 合計ﾌﾗｸﾞ */
	,@intRuikei int				/* 累計ﾌﾗｸﾞ */
	,@intSitei int					/* 対象日付設定 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PA_営業報告
//  版数		: 001
//  機能概要	: WK_営業報告時間にデータ更新
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/07/31 Ver 001 by Hayashida.
//  更新履歴　	: 2001/09/10 Ver 001 by Otani.
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

/*--------------------
	    定義       	     
--------------------*/

DECLARE @numChkCd	 	 	numeric(8,0)				/* 存在チェック用 */
DECLARE @varChkJikan	 	 	varchar(4)				/* 時間格納用 */
DECLARE @numJikan	 	 	numeric(8,0)				/* 時間格納用 */
DECLARE @numFun		 	 	numeric(8,0)				/* 分格納用 */
DECLARE @numTenpoCd	 	 	numeric(8,0)				/* 店舗ｺｰﾄﾞ */
DECLARE @numStart	        		int					/* カウンター */
DECLARE @numTenpoCnt	        		int					/* 店舗用カウンター */

DECLARE @numKyakusuO 	 		numeric(8,0)				/* 客数オーダー */
DECLARE @numKingakuO	 	 	numeric(8,0)				/* 金額オーダー */
DECLARE @numKyakusuS 	 		numeric(8,0)				/* 客数清算 */
DECLARE @numKingakuS	 	 	numeric(8,0)				/* 金額清算 */
DECLARE @numKyakusuORui 		numeric(8,0)				/* 客数オーダー累計*/
DECLARE @numKingakuORui		numeric(8,0)				/* 金額オーダー累計 */
DECLARE @numKyakusuSRui 		numeric(8,0)				/* 客数清算累計*/
DECLARE @numKingakuSRui	 	numeric(8,0)				/* 金額清算累計*/
DECLARE @numKyakusu	 	 	numeric(8,0)				/* 客数 */
DECLARE @numKingaku	 	 	numeric(8,0)				/* 金額 */
DECLARE @numKyakusuRui	 		numeric(8,0)				/* 客数累計 */
DECLARE @numKingakuRui	 		numeric(8,0)				/* 金額累計 */
DECLARE @numKyakutan	 		numeric(8,0)				/* 客単価 */
DECLARE @numKyakutanRui 		numeric(8,0)				/* 客単価累計 */
DECLARE @numTenko	 		numeric(1,0)				/* 天候 */

--カーソル用--
DECLARE @intSyuturyoku 			numeric(2,0)				/* 出力順 */
DECLARE @intKaishi 				numeric(2,0)				/* 開始時間 */
DECLARE @intSyuryo 			numeric(2,0)				/* 終了時間 */
DECLARE @intKaishiFun			numeric(2,0)				/* 開始分 */
DECLARE @intSyuryoFun 			numeric(2,0)				/* 終了分 */

--日またがり用--
DECLARE @numCntTimeF 	 		numeric(10,0)				/* カウント時間開始 */
DECLARE @numCntTimeT	 		numeric(10,0)				/* カウント時間終了 */

--時間帯カウント用--
--DECLARE @numCntJikan	 		numeric(10,0)				/* カウント時間 */
--DECLARE @numCntFun	 		numeric(10,0)				/* カウント分 */
DECLARE @varTime		 		varchar(4)				/* 時間帯文字列 */
DECLARE @varTimeT		 	varchar(4)				/* 時間帯文字列 */

--更新データチェック用--
DECLARE @numKensu	        		int					/* 更新件数 */

SET NOCOUNT ON									/* コメントを表示させない */


/*--------------------------------------------------------------------------------
	ﾒｲﾝその1：ﾒﾆｭｰﾃﾞｰﾀを登録する
---------------------------------------------------------------------------------*/

/*--------------------------------------
   ﾒﾆｭｰｸﾞﾙｰﾌﾟ・ﾒﾆｭｰ部門ごとにﾜｰｸﾌｧｲﾙに更新
--------------------------------------*/

BEGIN TRANSACTION	/* トランザクション */	

	SET @numTenpoCnt=0

WHILE (@numTenpoCnt<@intTenpoCnt)
	BEGIN

	SET @numStart =0
	SET @numTenpoCd= CONVERT(numeric,SUBSTRING(@varMeisaiDataTenpo,@numTenpoCnt*4+1,4)) 

	------------------
	--  客数・金額
	------------------
	/*----------------------
	   	ﾜｰｸﾌｧｲﾙに更新
	----------------------*/

	/* 店舗存在ﾁｪｯｸ */
	IF @intSitei = 3
		BEGIN
		/* 日別 */
			SET @numChkCd=Null

			IF @intRuikei = 1
			--累計あり

				BEGIN
					SELECT @numChkCd=店舗CD
					FROM A_日別ﾒﾆｭｰF 
					WHERE 企業CD=@intKigyoCd AND
						 店舗CD=@numTenpoCd AND
						 売上日>=@varUriageRuiFrom AND
						 売上日<=@varUriageRuiTo	


					/*データがあった場合*/
					IF @numChkCd IS Not Null
						BEGIN	
						--①累計金額追加
							INSERT INTO WA_営業報告ﾒﾆｭｰ
									(SESSIONID,
									作成日時,
									合計ﾌﾗｸﾞ,
									企業CD,
									店舗CD,
									店舗名称,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									ﾒﾆｭｰ部門CD,
									ﾒﾆｭｰ部門名称,
									累計金額)			
							SELECT 
									@varSessionID,
									@varSysDate,
									@intGoukei,
									A_日別ﾒﾆｭｰF.企業CD, 
									A_日別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 			
									Sum(A_日別ﾒﾆｭｰF.売価金額)
							FROM 		A_日別ﾒﾆｭｰF 
							INNER JOIN 	M_店舗 
							ON 		A_日別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
							AND 		A_日別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
							WHERE 
									A_日別ﾒﾆｭｰF.企業CD=@intKigyoCd 
							AND 		A_日別ﾒﾆｭｰF.店舗CD=@numTenpoCd
							AND		A_日別ﾒﾆｭｰF.売上日>=@varUriageRuiFrom 
							AND		A_日別ﾒﾆｭｰF.売上日<=@varUriageRuiTo
							GROUP BY 
									A_日別ﾒﾆｭｰF.企業CD, 
									A_日別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,	
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称	
	
							IF @@error <> 0 GOTO Error_RollBack

						--②日計金額更新
							UPDATE WA_営業報告ﾒﾆｭｰ SET
								  金額			= WK_日別ﾒﾆｭｰF.金額
							FROM WA_営業報告ﾒﾆｭｰ,
								(SELECT 
									A_日別ﾒﾆｭｰF.企業CD, 
									A_日別ﾒﾆｭｰF.店舗CD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 
									SUM(A_日別ﾒﾆｭｰF.売価金額) AS 金額
								FROM A_日別ﾒﾆｭｰF
								WHERE A_日別ﾒﾆｭｰF.企業CD=@intKigyoCd AND
									 A_日別ﾒﾆｭｰF.店舗CD=@numTenpoCd AND
									 A_日別ﾒﾆｭｰF.売上日>=@varUriageFrom AND
									 A_日別ﾒﾆｭｰF.売上日<=@varUriageTo
								GROUP BY 
									A_日別ﾒﾆｭｰF.企業CD, 
									A_日別ﾒﾆｭｰF.店舗CD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称) 
								AS WK_日別ﾒﾆｭｰF
							WHERE  WA_営業報告ﾒﾆｭｰ.SESSIONID = @varSessionID AND
								  WA_営業報告ﾒﾆｭｰ.作成日時 = @varSysDate AND
								  WA_営業報告ﾒﾆｭｰ.企業CD = WK_日別ﾒﾆｭｰF.企業CD AND
								  WA_営業報告ﾒﾆｭｰ.店舗CD = WK_日別ﾒﾆｭｰF.店舗CD AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰ部門CD = WK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰ部門名称 = WK_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称

							IF @@error <> 0 GOTO Error_RollBack

						END

				END
			ELSE
			--累計なし

				BEGIN
					SELECT @numChkCd=店舗CD
					FROM A_日別ﾒﾆｭｰF 
					WHERE 企業CD=@intKigyoCd AND
						 店舗CD=@numTenpoCd AND
						 売上日>=@varUriageFrom AND
						 売上日<=@varUriageTo	
	

					/*データがあった場合*/
					IF @numChkCd IS Not Null
						BEGIN	
						--①日計金額追加

							INSERT INTO WA_営業報告ﾒﾆｭｰ
									(SESSIONID,
									作成日時,
									合計ﾌﾗｸﾞ,
									企業CD,
									店舗CD,
									店舗名称,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									ﾒﾆｭｰ部門CD,
									ﾒﾆｭｰ部門名称,
									金額)			
							SELECT 
									@varSessionID,
									@varSysDate,
									@intGoukei,
									A_日別ﾒﾆｭｰF.企業CD, 
									A_日別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 			
									Sum(A_日別ﾒﾆｭｰF.売価金額)
							FROM 		A_日別ﾒﾆｭｰF 
							INNER JOIN 	M_店舗 
							ON 		A_日別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
							AND 		A_日別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
							WHERE 
									A_日別ﾒﾆｭｰF.企業CD=@intKigyoCd 
							AND 		A_日別ﾒﾆｭｰF.店舗CD=@numTenpoCd
							AND		A_日別ﾒﾆｭｰF.売上日>=@varUriageFrom 
							AND		A_日別ﾒﾆｭｰF.売上日<=@varUriageTo
							GROUP BY 
									A_日別ﾒﾆｭｰF.企業CD, 
									A_日別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,	
									A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称	
	
							IF @@error <> 0 GOTO Error_RollBack

						END	
				END
		END
	ELSE IF  @intSitei = 2
		BEGIN
		/* 月別 */
			SET @numChkCd=Null

			IF @intRuikei = 1
			--累計あり

				BEGIN
					SELECT @numChkCd=店舗CD
					FROM A_月別ﾒﾆｭｰF 
					WHERE 企業CD=@intKigyoCd AND
						 店舗CD=@numTenpoCd AND
						 売上年月>=LEFT(@varUriageRuiFrom,7) AND
						 売上年月<=LEFT(@varUriageRuiTo,7)	


					/*データがあった場合*/
					IF @numChkCd IS Not Null
						BEGIN	
						--①累計金額追加
							INSERT INTO WA_営業報告ﾒﾆｭｰ
									(SESSIONID,
									作成日時,
									合計ﾌﾗｸﾞ,
									企業CD,
									店舗CD,
									店舗名称,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									ﾒﾆｭｰ部門CD,
									ﾒﾆｭｰ部門名称,
									累計金額)			
							SELECT 
									@varSessionID,
									@varSysDate,
									@intGoukei,
									A_月別ﾒﾆｭｰF.企業CD, 
									A_月別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 			
									Sum(A_月別ﾒﾆｭｰF.売価金額)
							FROM 		A_月別ﾒﾆｭｰF 
							INNER JOIN 	M_店舗 
							ON 		A_月別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
							AND 		A_月別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
							WHERE 
									A_月別ﾒﾆｭｰF.企業CD=@intKigyoCd 
							AND 		A_月別ﾒﾆｭｰF.店舗CD=@numTenpoCd
							AND		A_月別ﾒﾆｭｰF.売上年月>=LEFT(@varUriageRuiFrom,7) 
							AND		A_月別ﾒﾆｭｰF.売上年月<=LEFT(@varUriageRuiTo,7)
							GROUP BY 
									A_月別ﾒﾆｭｰF.企業CD, 
									A_月別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,	
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称	
	
							IF @@error <> 0 GOTO Error_RollBack

						--②日計金額更新
							UPDATE WA_営業報告ﾒﾆｭｰ SET
								  金額			= WK_月別ﾒﾆｭｰF.金額
							FROM WA_営業報告ﾒﾆｭｰ,
								(SELECT 
									A_月別ﾒﾆｭｰF.企業CD, 
									A_月別ﾒﾆｭｰF.店舗CD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 
									SUM(A_月別ﾒﾆｭｰF.売価金額) AS 金額
								FROM A_月別ﾒﾆｭｰF
								WHERE A_月別ﾒﾆｭｰF.企業CD=@intKigyoCd AND
									 A_月別ﾒﾆｭｰF.店舗CD=@numTenpoCd AND
									 A_月別ﾒﾆｭｰF.売上年月>=LEFT(@varUriageFrom,7) AND
									 A_月別ﾒﾆｭｰF.売上年月<=LEFT(@varUriageTo,7)
								GROUP BY 
									A_月別ﾒﾆｭｰF.企業CD, 
									A_月別ﾒﾆｭｰF.店舗CD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称) 
								AS WK_月別ﾒﾆｭｰF
							WHERE  WA_営業報告ﾒﾆｭｰ.SESSIONID = @varSessionID AND
								  WA_営業報告ﾒﾆｭｰ.作成日時 = @varSysDate AND
								  WA_営業報告ﾒﾆｭｰ.企業CD = WK_月別ﾒﾆｭｰF.企業CD AND
								  WA_営業報告ﾒﾆｭｰ.店舗CD = WK_月別ﾒﾆｭｰF.店舗CD AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰ部門CD = WK_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AND
								  WA_営業報告ﾒﾆｭｰ.ﾒﾆｭｰ部門名称 = WK_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称

							IF @@error <> 0 GOTO Error_RollBack

						END

				END
			ELSE
			--累計なし

				BEGIN
					SELECT @numChkCd=店舗CD
					FROM A_月別ﾒﾆｭｰF 
					WHERE 企業CD=@intKigyoCd AND
						 店舗CD=@numTenpoCd AND
						 売上年月>=LEFT(@varUriageFrom,7) AND
						 売上年月<=LEFT(@varUriageTo,7)	
	

					/*データがあった場合*/
					IF @numChkCd IS Not Null
						BEGIN	
						--①日計金額追加

							INSERT INTO WA_営業報告ﾒﾆｭｰ
									(SESSIONID,
									作成日時,
									合計ﾌﾗｸﾞ,
									企業CD,
									店舗CD,
									店舗名称,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									ﾒﾆｭｰ部門CD,
									ﾒﾆｭｰ部門名称,
									金額)			
							SELECT 
									@varSessionID,
									@varSysDate,
									@intGoukei,
									A_月別ﾒﾆｭｰF.企業CD, 
									A_月別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 			
									Sum(A_月別ﾒﾆｭｰF.売価金額)
							FROM 		A_月別ﾒﾆｭｰF 
							INNER JOIN 	M_店舗 
							ON 		A_月別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
							AND 		A_月別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
							WHERE 
									A_月別ﾒﾆｭｰF.企業CD=@intKigyoCd 
							AND 		A_月別ﾒﾆｭｰF.店舗CD=@numTenpoCd
							AND		A_月別ﾒﾆｭｰF.売上年月>=LEFT(@varUriageFrom,7) 
							AND		A_月別ﾒﾆｭｰF.売上年月<=LEFT(@varUriageTo,7)
							GROUP BY 
									A_月別ﾒﾆｭｰF.企業CD, 
									A_月別ﾒﾆｭｰF.店舗CD, 
									M_店舗.店舗名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,	
									A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称	
	
							IF @@error <> 0 GOTO Error_RollBack

						END	
				END
		END

	ELSE
		BEGIN			
		/* 年別 */

			SET @numChkCd=Null

			SELECT @numChkCd=店舗CD
			FROM A_月別ﾒﾆｭｰF 
			WHERE 企業CD=@intKigyoCd AND
				 店舗CD=@numTenpoCd AND
				 売上年度>=LEFT(@varUriageFrom,4) AND
				 売上年度<=LEFT(@varUriageTo,4)	


			/*データがあった場合*/
			IF @numChkCd IS Not Null
				BEGIN	
				--①日計金額追加

					INSERT INTO WA_営業報告ﾒﾆｭｰ
							(SESSIONID,
							作成日時,
							合計ﾌﾗｸﾞ,
							企業CD,
							店舗CD,
							店舗名称,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
							ﾒﾆｭｰ部門CD,
							ﾒﾆｭｰ部門名称,
							金額)			
					SELECT 
							@varSessionID,
							@varSysDate,
							@intGoukei,
							A_月別ﾒﾆｭｰF.企業CD, 
							A_月別ﾒﾆｭｰF.店舗CD, 
							M_店舗.店舗名称, 
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, 			
							Sum(A_月別ﾒﾆｭｰF.売価金額)
					FROM 		A_月別ﾒﾆｭｰF 
					INNER JOIN 	M_店舗 
					ON 		A_月別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
					AND 		A_月別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
					WHERE 
							A_月別ﾒﾆｭｰF.企業CD=@intKigyoCd 
					AND 		A_月別ﾒﾆｭｰF.店舗CD=@numTenpoCd
					AND		A_月別ﾒﾆｭｰF.売上年度>=LEFT(@varUriageFrom,4) 
					AND		A_月別ﾒﾆｭｰF.売上年度<=LEFT(@varUriageTo,4)
					GROUP BY 
							A_月別ﾒﾆｭｰF.企業CD, 
							A_月別ﾒﾆｭｰF.店舗CD, 
							M_店舗.店舗名称, 
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,	
							A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称	

					IF @@error <> 0 GOTO Error_RollBack

				END	
		END




	SET @numTenpoCnt=@numTenpoCnt+1

END


/*---------------
      総合計
    合計ﾌﾗｸﾞ=1のとき
---------------*/

IF  @intGoukei=1

	BEGIN

	INSERT INTO WA_営業報告ﾒﾆｭｰ
			 (SESSIONID,
			  作成日時,
			  合計ﾌﾗｸﾞ,
			  企業CD,
			  店舗CD,
			  店舗名称,
			  ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
			  ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
			  ﾒﾆｭｰ部門CD,
			  ﾒﾆｭｰ部門名称,
			  金額,
			  累計金額)
	SELECT 
		@varSessionID,
		@varSysDate,
		@intGoukei,
		企業CD,
		9999,
		'総合計',
		ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
		ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
		ﾒﾆｭｰ部門CD,
		ﾒﾆｭｰ部門名称,
		SUM(金額),
		SUM(累計金額)
	FROM WA_営業報告ﾒﾆｭｰ
	WHERE SESSIONID=@varSessionID AND
		 作成日時=@varSysDate
	GROUP BY 
		企業CD,
		ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
		ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
		ﾒﾆｭｰ部門CD,
		ﾒﾆｭｰ部門名称

	IF @@error <> 0 GOTO Error_RollBack

	END

COMMIT TRANSACTION		/* コミット */

/*--------------------------------------------------------------------------------
	ﾒｲﾝその2：時間帯ﾃﾞｰﾀを登録する
---------------------------------------------------------------------------------*/

/*-------------------------------
   出力順にﾜｰｸﾌｧｲﾙに更新
   時間ごとにﾜｰｸﾌｧｲﾙに登録する
-------------------------------*/

SET @numTenpoCnt=0

BEGIN TRANSACTION	
/* トランザクション */	

WHILE (@numTenpoCnt<@intTenpoCnt)
	BEGIN

	SET @numStart =0
	SET @numTenpoCd= CONVERT(numeric,SUBSTRING(@varMeisaiDataTenpo,@numTenpoCnt*4+1,4)) 

	--------------------------------------
	--  対象日付が一日のときのみ天候を抽出する
	--------------------------------------	
	SET @numTenko=0

	IF @varUriageFrom = @varUriageTo
		BEGIN

			SELECT @numTenko = 天候
			FROM A_日別売上F
			WHERE A_日別売上F.企業CD=@intKigyoCd AND
				 A_日別売上F.店舗CD=@numTenpoCd AND
				 A_日別売上F.売上日=@varUriageFrom

		END

	WHILE (@numStart <@intJikantaiCount)
		BEGIN

		SET @varChkJikan= SUBSTRING(@varMeisaiDataJikan,@numStart*4+1,4) 

		SET @numJikan =CONVERT(numeric,left(@varChkJikan,2))
		SET @numFun = CONVERT(numeric,right(@varChkJikan,2))

		/* データ存在チェック */
		SET @numChkCd=Null

		IF @intSitei = 3
		/* 日別 */
			BEGIN

				------------------
				--  客数・金額
				------------------
				SET @numKyakusuO=0
				SET @numKingakuO=0
				SET @numKyakusuS=0
				SET @numKingakuS=0
	
				SELECT @numChkCd=店舗CD,
					  @numKyakusuO = Sum(O客数),
				            @numKingakuO = Sum(O金額),
					  @numKyakusuS = Sum(S客数),
				            @numKingakuS = Sum(S金額)
				FROM A_日別時間売上F
				WHERE A_日別時間売上F.企業CD=@intKigyoCd AND
					 A_日別時間売上F.店舗CD=@numTenpoCd AND
					 A_日別時間売上F.売上日>=@varUriageFrom AND
					 A_日別時間売上F.売上日<=@varUriageTo AND
					 時間=@numJikan AND
					 分=@numFun
				GROUP BY 店舗CD

			END
		ELSE IF @intSitei = 2
		/* 月別 */
			BEGIN
	
				------------------
				--  客数・金額
				------------------
				SET @numKyakusuO=0
				SET @numKingakuO=0
				SET @numKyakusuS=0
				SET @numKingakuS=0
				SET @numTenko=0
	
				SELECT @numChkCd=店舗CD,
				            @numKyakusuO = Sum(O客数),
				            @numKingakuO = Sum(O金額),
					  @numKyakusuS = Sum(S客数),
				            @numKingakuS = Sum(S金額)
				FROM A_月別時間売上F
				WHERE A_月別時間売上F.企業CD=@intKigyoCd AND
					 A_月別時間売上F.店舗CD=@numTenpoCd AND
					 A_月別時間売上F.売上年月>=Left(@varUriageFrom,7) AND
					 A_月別時間売上F.売上年月<=Left(@varUriageTo,7) AND
					 時間=@numJikan AND
					 分=@numFun
				GROUP BY 店舗CD

			END
		ELSE
		/* 年別 */
			BEGIN
	
				------------------
				--  客数・金額
				------------------
				SET @numKyakusuO=0
				SET @numKingakuO=0
				SET @numKyakusuS=0
				SET @numKingakuS=0
				SET @numTenko=0
	
				SELECT @numChkCd=店舗CD,
				            @numKyakusuO = Sum(O客数),
				            @numKingakuO = Sum(O金額),
					  @numKyakusuS = Sum(S客数),
				            @numKingakuS = Sum(S金額)
				FROM A_月別時間売上F
				WHERE A_月別時間売上F.企業CD=@intKigyoCd AND
					 A_月別時間売上F.店舗CD=@numTenpoCd AND
					 A_月別時間売上F.売上年度>=Left(@varUriageFrom,4) AND
					 A_月別時間売上F.売上年度<=Left(@varUriageTo,4) AND
					 時間=@numJikan AND
					 分=@numFun
				GROUP BY 店舗CD


			END
	
		------------
		--  累計
		------------

		IF @intSitei = 3
		/* 日別 */
			BEGIN

			--------------------
			--  累計客数・金額
			--------------------
			SET @numKyakusuORui=0
			SET @numKingakuORui=0
			SET @numKyakusuSRui=0
			SET @numKingakuSRui=0
	
			SELECT @numKyakusuORui = Sum(O客数),
			            @numKingakuORui = Sum(O金額),
				  @numKyakusuSRui = Sum(S客数),
			            @numKingakuSRui = Sum(S金額)
			FROM A_日別時間売上F
			WHERE 企業CD=@intKigyoCd AND
				 店舗CD=@numTenpoCd AND
				 売上日>=@varUriageRuiFrom AND
				 売上日<=@varUriageRuiTo AND
				 時間=@numJikan AND
				 分=@numFun


			END
		ELSE IF @intSitei = 2
		/* 月別 */
			BEGIN

				--------------------
				--  累計客数・金額
				--------------------
				SET @numKyakusuORui=0
				SET @numKingakuORui=0
				SET @numKyakusuSRui=0
				SET @numKingakuSRui=0
		
				SELECT @numKyakusuORui = Sum(O客数),
				            @numKingakuORui = Sum(O金額),
					  @numKyakusuSRui = Sum(S客数),
				            @numKingakuSRui = Sum(S金額)
				FROM A_月別時間売上F
				WHERE 企業CD=@intKigyoCd AND
					 店舗CD=@numTenpoCd AND
					 売上年月>=Left(@varUriageRuiFrom,7) AND
					 売上年月<=Left(@varUriageRuiTo,7) AND
					 時間=@numJikan AND
					 分=@numFun

			END
		ELSE
		/* 年別 */
			BEGIN
	
				--------------------
				--  累計客数・金額
				--------------------
				SET @numKyakusuORui=0
				SET @numKingakuORui=0
				SET @numKyakusuSRui=0
				SET @numKingakuSRui=0
		
				SELECT @numKyakusuORui = Sum(O客数),
				            @numKingakuORui = Sum(O金額),
					  @numKyakusuSRui = Sum(S客数),
				            @numKingakuSRui = Sum(S金額)
				FROM A_月別時間売上F
				WHERE 企業CD=@intKigyoCd AND
					 店舗CD=@numTenpoCd AND
					 売上年度>=Left(@varUriageRuiFrom,4) AND
					 売上年度<=Left(@varUriageRuiTo,4) AND
					 時間=@numJikan AND
					 分=@numFun

			END

		-----------------
		-- 客単価など
		-----------------

		/*データがあった場合*/
		IF @numChkCd IS Not Null
			BEGIN

				SET @numKyakutan=
				CASE 
					WHEN @numKingaku=0 OR @numKingaku IS NULL THEN 0
					ELSE 
						@numKingaku/@numKyakusu
				END
		
				/* オーダー時間・清算時間 */
				IF @intSeisan=1
					BEGIN
						SET @numKyakusu=
						CASE 
						WHEN @numKyakusuO=0 OR @numKyakusuO IS NULL THEN 0
						ELSE  @numKyakusuO
						END
		
						SET @numKingaku=
						CASE 
						WHEN @numKingakuO=0 OR @numKingakuO IS NULL THEN 0
						ELSE  @numKingakuO
						END	
		
						SET @numKyakusuRui=
						CASE 
						WHEN @numKyakusuORui=0 OR @numKyakusuORui IS NULL OR @intRuikei = 0 THEN 0
						ELSE  @numKyakusuORui
						END
		
						SET @numKingakuRui=
						CASE 
						WHEN @numKingakuORui=0 OR @numKingakuORui IS NULL OR @intRuikei = 0 THEN 0
						ELSE  @numKingakuORui
						END	
					END
				ELSE
					BEGIN
						SET @numKyakusu=
						CASE 
						WHEN @numKyakusuS=0 OR @numKyakusuS IS NULL THEN 0
						ELSE  @numKyakusuS
						END
		
						SET @numKingaku=
						CASE 
						WHEN @numKingakuS=0 OR @numKingakuS IS NULL THEN 0
						ELSE  @numKingakuS
						END	
		
						SET @numKyakusuRui=
						CASE 
						WHEN @numKyakusuSRui=0 OR @numKyakusuSRui IS NULL OR @intRuikei = 0 THEN 0
						ELSE  @numKyakusuSRui
						END
		
						SET @numKingakuRui=
						CASE 
						WHEN @numKingakuSRui=0 OR @numKingakuSRui IS NULL OR @intRuikei = 0 THEN 0
						ELSE  @numKingakuSRui
						END	
					END
		
				/* 客単価 */
				SET @numKyakutan=
				CASE 
					WHEN @numKingaku=0 OR @numKingaku IS NULL THEN 0
					ELSE 
						@numKingaku/@numKyakusu
				END
		
				SET @numKyakutanRui=
				CASE 
					WHEN @numKingakuRui=0 OR @numKingakuRui IS NULL OR @intRuikei = 0 THEN 0
					ELSE 
						@numKingakuRui/@numKyakusuRui
				END
			
			/*----------------------
			   	ﾜｰｸﾌｧｲﾙに更新
			----------------------*/
			INSERT INTO WA_営業報告時間
					 (SESSIONID,
					 作成日時,
					 企業CD,
					 店舗CD,
					 天候,
					 時間出力順,
					 時間帯出力順,
					 時間名称,
					 時間帯名称,
					 金額客数,
					 金額売上,
					 金額客単価,		
					 累計客数,
					 累計売上,
					 累計客単価)
					 VALUES
					 (@varSessionID,
					  @varSysDate,
					  @intKigyoCd,
					  @numTenpoCd,
					  @numTenko,
					  @numStart,
					  0,
					  @varChkJikan,
					  Null,
					  @numKyakusu,
					  @numKingaku,
					  @numKyakutan,
					  @numKyakusuRui,
					  @numKingakuRui,
					  @numKyakutanRui)
	
			IF @@error <> 0 GOTO Error_RollBack

			END

		SET @numStart=@numStart+1
	
	END		
	
	SET @numTenpoCnt=@numTenpoCnt+1

END

COMMIT TRANSACTION		/* コミット */


/*-------------------------------------
    M_時間帯を読み込む
    WK_営業報告時間に時間帯ごとに更新する
---------------------------------------*/

BEGIN TRANSACTION	/* トランザクション */

DECLARE main_cursor CURSOR FOR

	SELECT 
		出力順, 
		開始時間, 
		終了時間,
		開始分, 
		終了分
	FROM M_時間帯
	WHERE 企業CD=@intKigyoCd 

/* カーソルオープン */
OPEN main_cursor

FETCH NEXT FROM main_cursor

INTO  
@intSyuturyoku,
@intKaishi,
@intSyuryo,
@intKaishiFun,
@intSyuryoFun


/* カーソルステータスが0になるまで */
WHILE @@FETCH_STATUS=0

BEGIN

	/* 開始時間セット 
	SET @numCntTimeF=CONVERT(numeric,CAST(@intKaishi AS varchar(2))+CAST(@intKaishiFun AS varchar(2)))*/
	/* 終了時間セット
	SET @numCntTimeT=CONVERT(numeric,CAST(@intSyuryo AS varchar(2))+CAST(@intSyuryoFun AS varchar(2))) */
	
	SET @varTime=CONVERT(varchar,RIGHT('00'+CAST(@intKaishi AS varchar(2)),2)+RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2))
	SET @varTimeT=CONVERT(varchar,RIGHT('00'+CAST(@intSyuryo AS varchar(2)),2)+RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2))

	/* 開始時間のほうが終了時間より大きい場合は、2400をプラス */
	IF @varTime>@varTimeT
		BEGIN

			/* 時間帯を更新する */
			UPDATE WA_営業報告時間 SET
					  時間帯出力順=@intSyuturyoku
					 ,時間帯名称=CAST(@intKaishi AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2) + '～' + CAST(@intSyuryo AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2)
			WHERE    SESSIONID=@varSessionID AND
				     作成日時=@varSysDate AND
				     企業CD=@intKigyoCd AND
				     時間名称>=@varTime AND
				     時間名称<='2400'

			IF @@error <> 0 GOTO Error_RollBack
			/* 時間帯を更新する */
			UPDATE WA_営業報告時間 SET
					  時間帯出力順=@intSyuturyoku
					 ,時間帯名称=CAST(@intKaishi AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2) + '～' + CAST(@intSyuryo AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2)
			WHERE    SESSIONID=@varSessionID AND
				     作成日時=@varSysDate AND
				     企業CD=@intKigyoCd AND

				     時間名称>='0000' AND
				     時間名称<@varTimeT

			IF @@error <> 0 GOTO Error_RollBack

		END
	ELSE
		BEGIN

			/* 時間帯を更新する */
			UPDATE WA_営業報告時間 SET
					  時間帯出力順=@intSyuturyoku
					 ,時間帯名称=CAST(@intKaishi AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2) + '～' + CAST(@intSyuryo AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2)
			WHERE    SESSIONID=@varSessionID AND
				     作成日時=@varSysDate AND
				     企業CD=@intKigyoCd AND
				     時間名称>=@varTime AND
				     時間名称<@varTimeT

			IF @@error <> 0 GOTO Error_RollBack
		END



	FETCH NEXT FROM main_cursor

	INTO  
	@intSyuturyoku,
	@intKaishi,
	@intSyuryo,
	@intKaishiFun,
	@intSyuryoFun

END

/*-----------------------*/
/*	カーソルクローズ	   */
/*--------------------- -*/

CLOSE main_cursor

DEALLOCATE main_cursor


/*---------------
      店舗名を更新
---------------*/

	UPDATE WA_営業報告時間 SET
			店舗名称=M_店舗.店舗名称
	FROM WA_営業報告時間 
	LEFT JOIN M_店舗 ON 
		(WA_営業報告時間.企業CD = M_店舗.企業CD) AND
		(WA_営業報告時間.店舗CD = M_店舗.店舗CD)  
	WHERE    SESSIONID=@varSessionID AND
		     作成日時=@varSysDate AND
		     WA_営業報告時間.企業CD=@intKigyoCd

	IF @@error <> 0 GOTO Error_RollBack

/*---------------
      総合計
    合計ﾌﾗｸﾞ=1のとき
---------------*/

IF  @intGoukei=1

	BEGIN

	INSERT INTO WA_営業報告時間
			 (SESSIONID,
			 作成日時,
			 企業CD,
			 店舗CD,
			 店舗名称,
			 時間出力順,
			 時間帯出力順,
			 時間名称,
			 時間帯名称,
			 金額客数,
			 金額売上,
			 金額客単価,		
			 累計客数,
			 累計売上,
			 累計客単価)
			 SELECT
			 @varSessionID,
			 @varSysDate,
			 @intKigyoCd,
			 9999,
			 '総合計',
			 時間出力順,
			 時間帯出力順,
			 時間名称,
			 時間帯名称,
			 SUM(金額客数),
			 SUM(金額売上),
			 SUM(金額客単価),	
			 SUM(累計客数),
			 SUM(累計売上),
			 SUM(累計客単価)
		FROM WA_営業報告時間
		WHERE SESSIONID=@varSessionID AND
			 作成日時=@varSysDate
		GROUP BY 
			企業CD,
			時間出力順,
			時間帯出力順,
			時間名称,
			時間帯名称
	
	IF @@error <> 0 GOTO Error_RollBack

	END



/* コミット */
	COMMIT TRANSACTION		


/* 更新データ件数チェック */
	SET @numKensu=Null
	SELECT @numKensu=COUNT(*)
	FROM  WA_営業報告ﾒﾆｭｰ
	WHERE SESSIONID=@varSessionID AND
		 作成日時=@varSysDate

	IF @numKensu=Null or @numKensu=0 RETURN -100

	SELECT @numKensu= COUNT(*)
	FROM  WA_営業報告時間
	WHERE SESSIONID=@varSessionID AND
		 作成日時=@varSysDate

	IF @numKensu=Null or @numKensu=0 RETURN -100


/*正常処理 */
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

