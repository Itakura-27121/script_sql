if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_ﾒﾆｭｰﾌﾘｰ集計]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_ﾒﾆｭｰﾌﾘｰ集計]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE [dbo].[PW_ﾒﾆｭｰﾌﾘｰ集計]
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output

AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:PW_ﾒﾆｭｰﾌﾘｰ集計
■	機能概要	:日別ﾒﾆｭｰﾌﾘｰ集計Fの集計を行う
■	引数		:@varZenkaiTime(IN)	前回集計日時
■				:@varKonkaiTime(IN)	今回集計日時
■	戻り値		:@msg(OUT)			エラーメッセージ
■	備考		:
■	更新履歴	:Rev 18.7.11 No.18_034  売上データダウンロード項目追加の件②(s-853) 新規作成  by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--★企業M★
DECLARE @numKigyoCd_M		numeric(8,0)		--企業CD
DECLARE @varKessanTuki		varchar(2)			--決算月
DECLARE @varKessanBi		varchar(2)			--決算日
DECLARE @numNendoFlg		numeric(1,0)		--年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg		numeric(1,0)		--月度ﾌﾗｸﾞ

--★日別ﾒﾆｭｰﾌﾘｰ集計F★
DECLARE @numKigyoCd_U		numeric(8,0)		--企業CD
DECLARE @numTenpoCd			numeric(4,0)		--店舗CD
DECLARE @varNengetudo		varchar(7)			--年月度

DECLARE @errcd				int					--エラーコード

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

	--●日別ﾒﾆｭｰﾌﾘｰ集計Fカーソル定義●
	DECLARE csrMenu CURSOR  FOR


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
			A_日別ﾒﾆｭｰﾌﾘｰ集計F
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
				A_月別ﾒﾆｭｰﾌﾘｰ集計F
			WHERE
				企業CD	=  @numKigyoCd_U
			AND	店舗CD	=  @numTenpoCd
			AND	売上年月	=  @varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO A_月別ﾒﾆｭｰﾌﾘｰ集計F (
				  企業CD
				 ,店舗CD
				 ,売上年月
				 ,売上年度
				 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
				 ,ﾒﾆｭｰ部門CD
				 ,ﾒﾆｭｰCD
				 ,ﾌﾘｰ1集計CD
				 ,ﾌﾘｰ2集計CD
				 ,ﾌﾘｰ3集計CD
				 ,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
				 ,ﾒﾆｭｰ部門名称
				 ,ﾒﾆｭｰ名称
				 ,ﾌﾘｰ1集計名称
				 ,ﾌﾘｰ2集計名称
				 ,ﾌﾘｰ3集計名称
				 ,数量
				 ,売価
				 ,原価
				 ,売価金額
				 ,原価金額
				 ,売上件数
				 ,ﾕｰｻﾞID
				 ,更新日付
			)
			SELECT 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, 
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
				END AS 売上年月,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				END AS 売上年度,
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD, 
				CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
				CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
				SUM(数量) AS 数量, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価, 
				SUM(売価金額) AS 売価金額, 
				SUM(原価金額) AS 原価金額, 
				COUNT(企業CD) AS 売上件数,
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
			FROM 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F
			GROUP BY 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD, 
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
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD, 
				CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END, 
				CASE WHEN A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 END, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.売価, 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.原価
			HAVING 
				A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD=@numKigyoCd_U 
			AND	A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD=@numTenpoCd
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

	set @msg = '「PW_ﾒﾆｭｰﾌﾘｰ集計」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '売上年月=[' + cast(@varNengetudo as varchar) + ']'

	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1