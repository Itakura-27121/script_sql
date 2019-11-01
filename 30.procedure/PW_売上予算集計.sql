SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PW_売上予算集計
GO

CREATE  PROCEDURE PW_売上予算集計
	@varZenkaiTime varchar(19)	/* 前回集計日時 */

AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_売上予算集計
■	版数		:	001
■	機能概要	:	日別売上予算Fの集計を行う
■	引数		:
■	戻り値		:
■	備考		:
■	更新履歴	: 2001/08/17 	新規作成 by 大谷
■	更新履歴	: 2003/03/03  Rev 1.1.0	年度取得部変更 By 山村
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

--★日別売上予算F★
DECLARE @numKigyoCd_U		numeric(8,0)			--企業CD
DECLARE @numTenpoCd		numeric(4,0)			--店舗CD
DECLARE @varNengetudo		varchar(7)			--年月度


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

	--●日別売上予算Fカーソル定義●
	DECLARE csrYosan CURSOR  FOR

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
			END

		FROM 
			A_日別売上予算F
		WHERE 
			企業CD	=   @numKigyoCd_M
		AND	更新日付	>= @varZenkaiTime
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
			END
	

	--●カーソルのオープン●
	OPEN csrYosan

	
	--●レコードデータの読み込み（日別売上予算F）●
	FETCH NEXT FROM csrYosan
	INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除
			DELETE FROM 
				A_月別売上予算F
			WHERE
				企業CD	=  @numKigyoCd_U
			AND	店舗CD	=  @numTenpoCd
			AND	売上年月	=  @varNengetudo


			IF @@error <> 0 GOTO Error_RollBack

			--データ追加
			INSERT INTO A_月別売上予算F ( 
				企業CD, 
				店舗CD, 
				売上年月, 
				売上年度, 
				客数, 
				金額, 
				売上件数, 
				ﾕｰｻﾞID,
				更新日付 )
			SELECT 
				A_日別売上予算F.企業CD, 
				A_日別売上予算F.店舗CD, 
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
				Sum(客数) AS 客数, 
				Sum(金額) AS 金額, 
				Count(企業CD) AS 売上件数,
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

			FROM 
				A_日別売上予算F
			GROUP BY 
				A_日別売上予算F.企業CD, 
				A_日別売上予算F.店舗CD, 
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
				
				END
			HAVING 
				A_日別売上予算F.企業CD=@numKigyoCd_U 
			AND 	A_日別売上予算F.店舗CD=@numTenpoCd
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



	
			IF @@error <> 0 GOTO Error_RollBack

			--●次レコードの読み込み●
			FETCH NEXT FROM csrYosan 
			INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo
			
		END

	/* ●カーソルを閉じる● */
	CLOSE csrYosan
	
	/* ●カーソルを削除● */
	DEALLOCATE csrYosan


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
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

