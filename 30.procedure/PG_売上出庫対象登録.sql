if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PG_売上出庫対象登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PG_売上出庫対象登録]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE   PROCEDURE PG_売上出庫対象登録
      @intKigyoCd     int          /* 企業CD */
    , @intTenpoCd     int          /* 店舗CD */
    , @strUriageDate  varchar(10)  /* 売上日 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名      : PG_売上出庫対象登録
//  機能概要    : [G_売上出庫対象F]を作成
//  引数        : @intKigyoCd     企業CD
//              : @intTenpoCd     店舗CD
//              : @strUriageDate  売上日
//  戻り値      : 0:正常/1:異常
//  備考        : 
//  更新履歴    : 2013/06/04 Rev 13.6.4 新規作成 by 江崎
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @varSimeNengetu      varchar(7)                  --締年月
DECLARE @numKessanbi         numeric(2,0)                --決算日
DECLARE @numGatudoFlg        numeric(1,0)                --月度ﾌﾗｸﾞ
DECLARE @varCompDate         varchar(10)                 --売上日と比較する日付
DECLARE @varSysDate          varchar(19)                 --ｼｽﾃﾑ日付
    
--SYSTEM日付取得
SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')


/*******************************************************
  登録対象データ判定
 *******************************************************/

--M_在庫ｺﾝﾄﾛｰﾙ読込

SET @varSimeNengetu = ''
SELECT
       @varSimeNengetu = [締年月]
  FROM 
       [M_在庫ｺﾝﾄﾛｰﾙ]
 WHERE 
       [企業CD]       =   @intKigyoCd
   AND [売上出庫ﾌﾗｸﾞ] =   1


-- データが存在しない場合、処理を行わない
IF @varSimeNengetu = ''  RETURN 0


--M_企業読込
SET @numKessanbi = 0
SELECT
        @numKessanbi  = [決算日]
       ,@numGatudoFlg = [月度ﾌﾗｸﾞ]
  FROM [M_企業]
 WHERE [企業CD]  =   @intKigyoCd


-- データが存在しない場合、処理を抜ける
IF @numKessanbi = 0 RETURN 0


--在庫コントロールマスタと企業マスタのデータより、締年月の最終日を取得する
IF @numKessanbi = 99
    -- 締年月の末日
    SET @varCompDate = CONVERT(varchar(10),DateAdd(day,-1,CAST(@varSimeNengetu + '/01' AS DATETIME)),111)
ELSE
    IF @numGatudoFlg = 0
        -- 締年月の一月後 + 決算日
        SET @varCompDate = Left(CONVERT(varchar(10),DateAdd(month,1,CAST(@varSimeNengetu + '/01' AS DATETIME)),111) ,7) + '/' + Right('00' + CONVERT(varchar, @numKessanbi), 2)
    ELSE
        -- 締年月 + 決算日
        SET @varCompDate = @varSimeNengetu + '/' + Right('00' + CONVERT(varchar, @numKessanbi), 2)


-- 引数の売上日 <= 締年月の最終日の場合、処理を抜ける
IF CONVERT(datetime, @strUriageDate) <= CONVERT(datetime, @varCompDate) RETURN 0


/*******************************************************
  G_売上出庫対象Fへの登録処理
 *******************************************************/

--登録処理実行
INSERT INTO G_売上出庫対象F
       ( 企業CD
       , 店舗CD
       , 売上日
       , ﾕｰｻﾞID
       , 更新日付
       ) 
SELECT @intKigyoCd
     , @intTenpoCd
     , @strUriageDate
     , 'stored'
     , @varSysDate
WHERE 
      NOT EXISTS (
                  SELECT * 
                    FROM G_売上出庫対象F 
                   WHERE 企業CD = @intKigyoCd
                     AND 店舗CD = @intTenpoCd
                     AND 売上日 = @strUriageDate
                 )

--エラーチェック
IF @@error <> 0 GOTO Error_RollBack


RETURN 0

/* エラー時処理 */
Error_RollBack:
    RETURN 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

