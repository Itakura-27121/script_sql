if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_時間別客層集計]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_時間別客層集計]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE  PROCEDURE PW_時間別客層集計
                  @varZenkaiTime varchar(19),
                  @varKonkaiTime varchar(19),
                  @msg varchar(8000) output

AS
/***************************************************************************************************
 *  オブジェクト  : ストアドプロシージャ
 *  関数名        : dbo.PW_時間別客層集計
 *  機能概要      : 時間別客層Fの集計用プロシージャ
 *  引数          : varZenkaiTime(IN)     : 前回集計日時
 *                : varKonkaiTime(IN)     : 今回集計日時
 *                : msg(OUT)              : エラーメッセージ
 *  戻値          : 成否
 *  備考          : 
 *  更新履歴      : Rev 17.3.24  [No.16_083] TECPOS 客層別売上集信対応 新規作成 by 江崎
 ***************************************************************************************************/

/*------------------*/
/*     定  義       */
/*------------------*/
--企業マスタ
DECLARE @numKigyoCd_M        numeric(8,0)            --企業CD
DECLARE @varKessanTuki       varchar(2)              --決算月
DECLARE @varKessanBi         varchar(2)              --決算日
DECLARE @numNendoFlg         numeric(1,0)            --年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg        numeric(1,0)            --月度ﾌﾗｸﾞ

--A_日別時間別客層2017F
DECLARE @numKigyoCd_U        numeric(8,0)            --企業CD
DECLARE @numTenpoCd          numeric(4,0)            --店舗CD
DECLARE @varNengetudo        varchar(7)              --年月度
DECLARE @numKyakusoCd        numeric(2,0)            --客層CD

DECLARE @intErrCd            int                     --エラーコード



/*------------------*/
/*     処  理       */
/*------------------*/

BEGIN TRANSACTION	/* トランザクション */

--企業マスタカーソル定義
DECLARE csrKigyo CURSOR  FOR

    SELECT
           企業CD
          ,CASE 決算月+1
                WHEN 13 THEN CONVERT(varchar, '01')
                ELSE RIGHT('00' + CONVERT(varchar, 決算月 + 1), 2)
           END
          ,CASE 決算日
                WHEN 99 THEN CONVERT(varchar,'00')
                ELSE RIGHT('00' + CONVERT(varchar, 決算日), 2)
           END
          ,年度ﾌﾗｸﾞ
          ,月度ﾌﾗｸﾞ
      FROM
           M_企業

--カーソルのオープン
OPEN csrKigyo

--レコードデータの読み込み（企業マスタ）
FETCH NEXT FROM csrKigyo
INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg

     --取得レコード数分繰り返す（企業CD分）
     WHILE @@FETCH_STATUS <> -1
     BEGIN

           --日別時間別客層2017Fカーソル定義
           DECLARE csrJikanKyakuso CURSOR  FOR

           SELECT
                  企業CD
                 ,店舗CD
                 ,CASE
                       WHEN @varKessanBi ='00' THEN
                            LEFT(売上日, 4)
                       WHEN SUBSTRING(売上日, 6, 2) = '12' AND SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                            CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 売上日)))
                       WHEN SUBSTRING(売上日,6,2) = '01' AND SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                            CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 売上日)))
                       ELSE LEFT(売上日, 4)
                  END  +  '/' +
                  CASE
                       WHEN @varKessanBi = '00' THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, 売上日)), 2)
                       WHEN SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 売上日))), 2)
                       WHEN SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 売上日)))), 2)
                  END
             FROM
                  A_日別時間別客層2017F
            WHERE
                  企業CD   =  @numKigyoCd_M
              AND 更新日付 >= @varZenkaiTime
              AND 更新日付 <  @varKonkaiTime

           UNION

           SELECT
                  企業CD
                 ,店舗CD
                 ,CASE
                       WHEN @varKessanBi ='00' THEN
                            LEFT(旧売上日, 4)
                       WHEN SUBSTRING(旧売上日, 6, 2) = '12' AND SUBSTRING(旧売上日, 9, 2) > @varKessanBi THEN
                            CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 旧売上日)))
                       WHEN SUBSTRING(旧売上日, 6, 2) = '01' AND SUBSTRING(旧売上日, 9, 2) <= @varKessanBi THEN
                            CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 旧売上日)))
                       ELSE LEFT(旧売上日, 4)
                  END  +  '/' + 
                  CASE
                       WHEN @varKessanBi ='00' THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, 旧売上日)), 2)
                       WHEN SUBSTRING(旧売上日, 9, 2) > @varKessanBi THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 旧売上日))), 2)
                       WHEN SUBSTRING(旧売上日, 9, 2) <= @varKessanBi THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 旧売上日)))), 2)
                  END
             FROM
                  AK_履歴F
            WHERE
                  企業CD   =  @numKigyoCd_M
              AND 更新日付 >= @varZenkaiTime
              AND 更新日付 <  @varKonkaiTime
              AND 旧売上日 >= '1950/01/01'

           UNION

           SELECT
                  企業CD
                 ,店舗CD
                 ,CASE
                       WHEN @varKessanBi = '00' THEN
                            LEFT(新売上日,4)
                       WHEN SUBSTRING(新売上日, 6, 2) = '12' AND SUBSTRING(新売上日, 9, 2) > @varKessanBi THEN
                            CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 新売上日)))
                       WHEN SUBSTRING(新売上日, 6, 2) = '01' AND SUBSTRING(新売上日, 9, 2) <= @varKessanBi THEN
                            CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 新売上日)))
                       ELSE LEFT(新売上日, 4)
                  END  +  '/' +
                  CASE
                       WHEN @varKessanBi ='00' THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, 新売上日)), 2)
                       WHEN SUBSTRING(新売上日, 9, 2) > @varKessanBi THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 新売上日))), 2)
                       WHEN SUBSTRING(新売上日, 9, 2) <= @varKessanBi THEN
                            RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 新売上日)))), 2)
                  END
             FROM
                  AK_履歴F
            WHERE
                  企業CD   =  @numKigyoCd_M
              AND 更新日付 >= @varZenkaiTime
              AND 更新日付 <  @varKonkaiTime
              AND 新売上日 <> '9999/99/99'

            GROUP BY
                     企業CD
                    ,店舗CD
                    ,CASE
                          WHEN @varKessanBi = '00' THEN
                               LEFT(新売上日,4)
                          WHEN SUBSTRING(新売上日, 6, 2) = '12' AND SUBSTRING(新売上日, 9, 2) > @varKessanBi THEN
                               CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 新売上日)))
                          WHEN SUBSTRING(新売上日, 6, 2) = '01' AND SUBSTRING(新売上日, 9, 2) <= @varKessanBi THEN
                               CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 新売上日)))
                          ELSE LEFT(新売上日, 4)
                     END  +  '/' +
                     CASE
                          WHEN @varKessanBi = '00' THEN
                               RIGHT('00' + CONVERT(varchar, DATEPART(mm, 新売上日)), 2)
                          WHEN SUBSTRING(新売上日, 9, 2) > @varKessanBi THEN
                               RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 新売上日))), 2)
                          WHEN SUBSTRING(新売上日, 9, 2) <= @varKessanBi THEN
                               RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 新売上日)))), 2)
                     END

           --カーソルのオープン
           OPEN csrJikanKyakuso

           --レコードデータの読み込み（日別時間別客層2017F）
           FETCH NEXT FROM csrJikanKyakuso
           INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

                --取得レコード数分繰り返す
                WHILE @@FETCH_STATUS <> -1
                BEGIN

                      --データ削除
                      DELETE FROM
                                  A_月別時間別客層2017F
                            WHERE
                                  企業CD   =  @numKigyoCd_U
                              AND 店舗CD   =  @numTenpoCd
                              AND 売上年月 =  @varNengetudo

                      SELECT @intErrCd = @@error
                      IF @intErrCd <> 0 GOTO Error_Proc

                      --データ追加
                      INSERT INTO A_月別時間別客層2017F
                                 (
                                  企業CD
                                 ,店舗CD
                                 ,売上年月
                                 ,売上年度
                                 ,時間
                                 ,分
                                 ,客層CD
                                 ,O組数
                                 ,O客数
                                 ,O金額
                                 ,S組数
                                 ,S客数
                                 ,S金額
                                 ,売上件数
                                 ,ﾕｰｻﾞID
                                 ,更新日付
                                 )
                      SELECT
                             A_日別時間別客層2017F.企業CD
                            ,A_日別時間別客層2017F.店舗CD
                            ,CASE
                                  WHEN @varKessanBi = '00' THEN
                                       LEFT(売上日,4)
                                  WHEN SUBSTRING(売上日, 6, 2) = '12' AND SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                                       CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 売上日)))
                                  WHEN SUBSTRING(売上日, 6, 2) = '01' AND SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                                       CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 売上日)))
                                  ELSE LEFT(売上日, 4)
                             END  +  '/' +
                             CASE
                                  WHEN @varKessanBi = '00' THEN RIGHT('00' + CONVERT(varchar, DATEPART(mm, 売上日)), 2)
                                  WHEN SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                                       RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 売上日))), 2)
                                  WHEN SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                                       RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 売上日)))), 2)
                             END
                            ,CASE
                                  WHEN CONVERT(varchar, SUBSTRING(売上日, 6, 5)) > @varKessanTuki + '/' + @varKessanBi THEN
                                       CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numNendoFlg, 売上日)))
                                  ELSE CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, -1, DATEADD(yyyy, @numNendoFlg, 売上日))))
                             END
                            ,A_日別時間別客層2017F.時間
                            ,A_日別時間別客層2017F.分
                            ,A_日別時間別客層2017F.客層CD
                            ,SUM(O組数) AS O組数
                            ,SUM(O客数) AS O客数
                            ,SUM(O金額) AS O金額
                            ,SUM(S組数) AS S組数
                            ,SUM(S客数) AS S客数
                            ,SUM(S金額) AS S金額
                            ,COUNT(企業CD) AS 売上件数
                            ,'GWF060'
                            ,REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

                        FROM
                             A_日別時間別客層2017F
                       GROUP BY
                             A_日別時間別客層2017F.企業CD
                            ,A_日別時間別客層2017F.店舗CD
                            ,CASE
                                  WHEN @varKessanBi = '00' THEN
                                       LEFT(売上日,4)
                                  WHEN SUBSTRING(売上日, 6, 2) = '12' AND SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                                       CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 売上日)))
                                  WHEN SUBSTRING(売上日, 6, 2) = '01' AND SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                                       CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 売上日)))
                                  ELSE LEFT(売上日, 4)
                             END  +  '/' + 
                             CASE
                                  WHEN @varKessanBi = '00' THEN
                                       RIGHT('00' + CONVERT(varchar, DATEPART(mm, 売上日)), 2)
                                  WHEN SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                                       RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 売上日))), 2)
                                  WHEN SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                                       RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 売上日)))), 2)
                             END
                            ,CASE
                                  WHEN CONVERT(varchar, SUBSTRING(売上日, 6, 5)) > @varKessanTuki + '/' + @varKessanBi THEN
                                       CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numNendoFlg, 売上日)))
                                  ELSE CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, -1, DATEADD(yyyy, @numNendoFlg, 売上日))))	
                             END
                            ,A_日別時間別客層2017F.時間
                            ,A_日別時間別客層2017F.分
                            ,A_日別時間別客層2017F.客層CD
                     HAVING
                             A_日別時間別客層2017F.企業CD = @numKigyoCd_U
                         AND A_日別時間別客層2017F.店舗CD = @numTenpoCd
                         AND (CASE
                                   WHEN @varKessanBi = '00' THEN
                                        LEFT(売上日,4)
                                   WHEN SUBSTRING(売上日, 6, 2) = '12' AND SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                                        CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg, 売上日)))
                                   WHEN SUBSTRING(売上日, 6, 2) = '01' AND SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                                        CONVERT(varchar, DATEPART(yyyy, DATEADD(yyyy, @numGetudoFlg - 1, 売上日)))
                                   ELSE LEFT(売上日, 4)
                              END  +  '/' +
                              CASE
                                   WHEN @varKessanBi = '00' THEN
                                        RIGHT('00' + CONVERT(varchar, DATEPART(mm, 売上日)), 2)
                                   WHEN SUBSTRING(売上日, 9, 2) > @varKessanBi THEN
                                        RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, @numGetudoFlg, 売上日))), 2)
                                   WHEN SUBSTRING(売上日, 9, 2) <= @varKessanBi THEN
                                        RIGHT('00' + CONVERT(varchar, DATEPART(mm, DATEADD(m, -1, DATEADD(m, @numGetudoFlg, 売上日)))), 2)
                              END) = @varNengetudo

                      SELECT @intErrCd = @@error
                      IF @intErrCd <> 0 GOTO Error_Proc

                      --次レコードの読み込み
                      FETCH NEXT FROM csrJikanKyakuso 
                      INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

                END

           --カーソルを閉じる
           CLOSE csrJikanKyakuso

           --カーソルを削除
           DEALLOCATE csrJikanKyakuso

           --企業CD・次レコードの読み込み
           FETCH NEXT FROM csrKigyo
           INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg

     END

--カーソルを閉じる
CLOSE csrKigyo

--カーソルを削除
DEALLOCATE csrKigyo


COMMIT TRANSACTION  /* コミット */
RETURN 0

/* エラー時処理 */
Error_Proc:

    set @msg = '「PW_時間別客層集計」にてエラー発生'
    set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@intErrCd as varchar) + ']'
    set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
    set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
    set @msg = @msg + '売上年月=[' + cast(@varNengetudo as varchar) + ']'

ROLLBACK TRANSACTION	/* ロールバック */
RETURN 1








GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

