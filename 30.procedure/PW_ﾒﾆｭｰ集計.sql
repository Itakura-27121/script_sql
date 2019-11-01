if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_ﾒﾆｭｰ集計]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_ﾒﾆｭｰ集計]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO




CREATE  PROCEDURE PW_ﾒﾆｭｰ集計
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output

AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_ﾒﾆｭｰ集計
■	版数		:	3.6.9
■	機能概要	:	日別ﾒﾆｭｰFの集計を行う
■	引数		:@varZenkaiTime(IN)	前回集計日時
■				:@varKonkaiTime(IN)	今回集計日時
■	戻り値		:@msg(OUT)					エラーメッセージ
■	備考		:
■	更新履歴	: 2001/08/17 	新規作成 by 大谷
■	更新履歴	: 2002/04/25  Rev 1.0.1	エラー時処理追加 By J.Yamaguchi
■	更新履歴	: 2003/06/09  Rev 3.6.9 集計対象取得方法変更 by 山村
■	更新履歴	: 2003/12/12  Rev 3.12.12 A_日別ﾒﾆｭｰF→VU_日別ﾒﾆｭｰFに変更(ﾊﾞｯｸｱｯﾌﾟに退避したﾃﾞｰﾀを更新対象にできるように) by 山村
■	更新履歴	: 2006/03/15  Rev 6.3.15 1950年以前を対象から除外 by toho大森
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--★企業M★
DECLARE @numKigyoCd_M		numeric(8,0)			--企業CD
DECLARE @varKessanTuki		varchar(2)			--決算月
DECLARE @varKessanBi		varchar(2)			--決算日
DECLARE @numNendoFlg		numeric(1,0)			--年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg		numeric(1,0)			--月度ﾌﾗｸﾞ

--★日別ﾒﾆｭｰF★
DECLARE @numKigyoCd_U		numeric(8,0)			--企業CD
DECLARE @numTenpoCd		numeric(4,0)			--店舗CD
DECLARE @varNengetudo		varchar(7)			--年月度
DECLARE @numGroupCd		numeric(4,0)			--ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
DECLARE @numBumonCd		numeric(4,0)			--ﾒﾆｭｰ部門CD
DECLARE @numMenuCd		varchar(20)			--ﾒﾆｭｰCD
DECLARE @numBaika		numeric(9,0)			--売価
DECLARE @numGenka		numeric(9,0)			--原価

DECLARE @errcd					int								--エラーコード

/*------------------*/
/*	処理       	*/
/*------------------*/


BEGIN TRANSACTION	/* トランザクション */


--◆企業Mカーソル定義◆
DECLARE csrKigyo CURSOR  FOR

	SELECT 
		企業CD,
		CASE 決算月+1
		WHEN 13 THEN CONVERT(varchar,'01')
		ELSE RIGHT('00' + CONVERT(varchar,決算月+1),2)
		END,
		CASE 決算日
		WHEN 99 THEN CONVERT(varchar,'00')
		ELSE RIGHT('00' + CONVERT(varchar,決算日),2)
		END,
		年度ﾌﾗｸﾞ,
		月度ﾌﾗｸﾞ
	FROM 
		M_企業



--◆カーソルのオープン◆
OPEN csrKigyo

--◆レコードデータの読み込み（企業M）◆
FETCH NEXT FROM csrKigyo
INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg


--◆取得レコード数分繰り返す（企業CD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN

	--●日別ﾒﾆｭｰFカーソル定義●
	DECLARE csrMenu CURSOR  FOR

-- 集計対象取得方法変更 --s
/*

		SELECT 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END,
			ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
			ﾒﾆｭｰ部門CD,
			ﾒﾆｭｰCD,
			売価,
			原価
		FROM 
			A_日別ﾒﾆｭｰF
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
		GROUP BY 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END,
			ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
			ﾒﾆｭｰ部門CD,
			ﾒﾆｭｰCD,
			売価,
			原価

*/


		SELECT 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END
		FROM 
			A_日別ﾒﾆｭｰF
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime

		UNION
			
		SELECT 
			企業CD,
			店舗CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(旧売上日,4)
			WHEN  SUBSTRING(旧売上日,6,2)='12' and SUBSTRING(旧売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,旧売上日)))
			WHEN  SUBSTRING(旧売上日,6,2)='01' and SUBSTRING(旧売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,旧売上日)))
			ELSE LEFT(旧売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,旧売上日)),2) 
			WHEN SUBSTRING(旧売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,旧売上日))),2) 
			WHEN SUBSTRING(旧売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,旧売上日)))),2)
			END
		FROM 
			AK_履歴F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
			AND	旧売上日 >= '1950/01/01'
		UNION
			
		SELECT 
			企業CD,
			店舗CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(新売上日,4)
			WHEN  SUBSTRING(新売上日,6,2)='12' and SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,新売上日)))
			WHEN  SUBSTRING(新売上日,6,2)='01' and SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,新売上日)))
			ELSE LEFT(新売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,新売上日)),2) 
			WHEN SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,新売上日))),2) 
			WHEN SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,新売上日)))),2)
			END
		FROM 
			AK_履歴F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
			AND	新売上日 <> '9999/99/99'

		GROUP BY 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(新売上日,4)
			WHEN  SUBSTRING(新売上日,6,2)='12' and SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,新売上日)))
			WHEN  SUBSTRING(新売上日,6,2)='01' and SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,新売上日)))
			ELSE LEFT(新売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,新売上日)),2) 
			WHEN SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,新売上日))),2) 
			WHEN SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,新売上日)))),2)
			END

-- 集計対象取得方法変更 --e

	--●カーソルのオープン●
	OPEN csrMenu

	
	--●レコードデータの読み込み（日別ﾒﾆｭｰF）●
	FETCH NEXT FROM csrMenu
	INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除

			DELETE FROM 
				A_月別ﾒﾆｭｰF
			WHERE
				企業CD	=  @numKigyoCd_U
			AND	店舗CD	=  @numTenpoCd
			AND	売上年月	=  @varNengetudo
--			AND	ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=  @numGroupCd
--			AND	ﾒﾆｭｰ部門CD	=  @numBumonCd
--			AND	ﾒﾆｭｰCD	=  @numMenuCd
--			AND	売価		=  @numBaika
--			AND	原価		=  @numGenka

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO A_月別ﾒﾆｭｰF ( 
				企業CD, 
				店舗CD, 
				売上年月, 
				売上年度,
				ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
				ﾒﾆｭｰ部門CD, 
				ﾒﾆｭｰCD, 
				ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
				ﾒﾆｭｰ部門名称, 
				ﾒﾆｭｰ名称, 
				数量, 
				売価, 
				原価, 
				売価金額, 
				原価金額, 
				売上件数,
				ﾕｰｻﾞID,
				更新日付 )
			SELECT 
				VU_日別ﾒﾆｭｰF.企業CD, 
				VU_日別ﾒﾆｭｰF.店舗CD, 
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				
				END,
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
				CASE WHEN VU_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE VU_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END, 
				CASE WHEN VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 END, 
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
				Sum(数量) AS 数量, 
				VU_日別ﾒﾆｭｰF.売価, 
				VU_日別ﾒﾆｭｰF.原価, 
				Sum(売価金額) AS 売価金額, 
				Sum(原価金額) AS 原価金額, 
				Count(企業CD) AS 売上件数,
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

			FROM 
				VU_日別ﾒﾆｭｰF
			GROUP BY 
				VU_日別ﾒﾆｭｰF.企業CD, 
				VU_日別ﾒﾆｭｰF.店舗CD, 
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				
				END,
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, 
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
				CASE WHEN VU_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE VU_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END, 
				CASE WHEN VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 END, 
				VU_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
				VU_日別ﾒﾆｭｰF.売価, 
				VU_日別ﾒﾆｭｰF.原価
			HAVING 
				VU_日別ﾒﾆｭｰF.企業CD=@numKigyoCd_U 
			AND 	VU_日別ﾒﾆｭｰF.店舗CD=@numTenpoCd
			AND	(CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END) =@varNengetudo
--			AND	A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD =  @numGroupCd
--			AND	A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD =  @numBumonCd
--			AND	A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD =  @numMenuCd
--			AND	A_日別ﾒﾆｭｰF.売価 =  @numBaika
--			AND	A_日別ﾒﾆｭｰF.原価 =  @numGenka


	
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--●次レコードの読み込み●
			FETCH NEXT FROM csrMenu 
			INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo
			
		END

	/* ●カーソルを閉じる● */
	CLOSE csrMenu
	
	/* ●カーソルを削除● */
	DEALLOCATE csrMenu


	--◆企業CD・次レコードの読み込み◆
	FETCH NEXT FROM csrKigyo 
	INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg

	
END

/* ◆カーソルを閉じる◆ */
CLOSE csrKigyo

/* ◆カーソルを削除◆ */
DEALLOCATE csrKigyo


COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_Proc:

	set @msg = '「PW_ﾒﾆｭｰ集計」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '売上年月=[' + cast(@varNengetudo as varchar) + ']'
	set @msg = @msg + 'ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=[' + cast(@numGroupCd as varchar) + ']'
	set @msg = @msg + 'ﾒﾆｭｰ部門CD=[' + cast(@numBumonCd as varchar) + ']'
	set @msg = @msg + 'ﾒﾆｭｰCD=[' + cast(@numMenuCd as varchar) + ']'
	set @msg = @msg + '売価=[' + cast(@numBaika as varchar) + ']'
	set @msg = @msg + '原価=[' + cast(@numGenka as varchar) + ']'

	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1








GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

