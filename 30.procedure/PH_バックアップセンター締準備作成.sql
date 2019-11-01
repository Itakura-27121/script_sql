SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 

DROP PROCEDURE PH_バックアップセンター締準備作成

GO


--☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆
--   関数名	  : PH_バックアップセンター締準備作成
--   機能概要 : バックアップセンターでの未受信出力用にH_締準備のデータ作成処理を行なう
--   引数     : 無し
--   戻り値   : 0；成功 1；失敗
--   備考     :
--   更新履歴 : Rev 12.8.28 新規作成 by 鈴木
--☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆
CREATE   PROCEDURE PH_バックアップセンター締準備作成
AS

SET NOCOUNT ON					/* コメントを表示させない */

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @varHacchuDate varchar(10)
DECLARE @intWeekDay    int

SET @varHacchuDate = Convert(Varchar, DateAdd(hour, 5, GetDate()), 111) -- Amazonサーバーのタイムゾーン補正で9時間進める + 発注日切替を加味するため4時間戻す = 5時間進める
SET @intWeekDay    = DatePart(weekday, DateAdd(hour, 5, GetDate()))

/*------------------*/
/*       処理       */
/*------------------*/

/* トランザクション開始 */
BEGIN TRANSACTION

/* 既存データ削除（ストアドによる作成分のみ） */
DELETE 
  FROM H_締準備F
 WHERE ﾕｰｻﾞID = 'system'

IF @@error <> 0 GOTO Error_RollBack

/* データ登録 */
INSERT INTO H_締準備F
     ( 仕入先CD
     , 営業所CD
     , 企業CD
     , 店舗CD
     , 配送ﾊﾟﾀｰﾝCD
     , 発注日
     , 締時間
     , 処理ﾌﾗｸﾞ
     , ﾕｰｻﾞID
     , 更新日付) 

SELECT WK_MAIN.仕入先CD
     , WK_MAIN.営業所CD
     , WK_MAIN.企業CD
     , WK_MAIN.店舗CD
     , WK_MAIN.配送ﾊﾟﾀｰﾝCD
     , WK_MAIN.発注日
     , WK_MAIN.締時間
     , 0
     , 'system'
     , Replace(convert(varchar,DateAdd(hour, 9, GetDate()),20), '-', '/')
  FROM (SELECT DISTINCT
               WK_ﾒｲﾝ.仕入先CD
             , IsNull(WK_ﾒｲﾝ.営業所CD, 0) AS 営業所CD
             , WK_ﾒｲﾝ.企業CD
             , WK_ﾒｲﾝ.店舗CD
             , WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD
             , @varHacchuDate AS 発注日
             , IsNull(WK_店舗日付.発注締時間
                , IsNull(WK_店舗日付全.発注締時間
                , IsNull(WK_全企営業所日付.発注締時間
                , IsNull(WK_全企営業所日付全.発注締時間
                , IsNull(WK_営業所日付.発注締時間
                , IsNull(WK_営業所日付全.発注締時間
                , IsNull(WK_全営業所日付.発注締時間
                , IsNull(WK_全営業所日付全.発注締時間
                , IsNull(WK_企業日付.発注締時間
                , IsNull(WK_企業日付全.発注締時間
                , IsNull(WK_仕入先日付.発注締時間
                , IsNull(WK_仕入先日付全.発注締時間
                , IsNull(WK_店舗曜日.発注締時間
                , IsNull(WK_営業所曜日.発注締時間
                , IsNull(WK_企業曜日.発注締時間,WK_ﾒｲﾝ.発注締時間
               ))))))))))))))) AS 締時間
          FROM (SELECT WK_配送ﾊﾟﾀｰﾝ.企業CD
                     , M_店舗仕入先選択.店舗CD
                     , WK_配送ﾊﾟﾀｰﾝ.仕入先CD
                     , M_仕入先営業所設定.営業所CD
                     , WK_配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝCD
                     , 0 AS 区分
                     , M_企業仕入先.発注締時間
                  FROM (SELECT 企業CD
                             , 仕入先CD
                             , 0 AS 配送ﾊﾟﾀｰﾝCD
                          FROM M_企業仕入先 WITH(NOLOCK)
                         UNION 
                        SELECT DISTINCT 企業CD
                             , 仕入先CD
                             , 配送ﾊﾟﾀｰﾝCD
                          FROM M_配送基本 WITH(NOLOCK)
                         UNION 
                        SELECT DISTINCT 企業CD
                             , 仕入先CD
                             , 配送ﾊﾟﾀｰﾝCD
                          FROM M_配送基本地区 WITH(NOLOCK)
                         UNION 
                        SELECT DISTINCT 企業CD
                             , 仕入先CD
                             , 配送ﾊﾟﾀｰﾝCD
                          FROM M_配送基本店舗 WITH(NOLOCK)
                       ) WK_配送ﾊﾟﾀｰﾝ
                 INNER JOIN
                       M_企業仕入先
                    ON WK_配送ﾊﾟﾀｰﾝ.企業CD   = M_企業仕入先.企業CD
                   AND WK_配送ﾊﾟﾀｰﾝ.仕入先CD = M_企業仕入先.仕入先CD
                 INNER JOIN
                       M_店舗仕入先選択 WITH(NOLOCK)
                    ON M_企業仕入先.企業CD   = M_店舗仕入先選択.企業CD
                   AND M_企業仕入先.仕入先CD = M_店舗仕入先選択.仕入先CD
                  LEFT JOIN
                       M_仕入先営業所設定 WITH(NOLOCK)
                    ON M_店舗仕入先選択.企業CD   = M_仕入先営業所設定.企業CD
                   AND M_店舗仕入先選択.店舗CD   = M_仕入先営業所設定.店舗CD
                   AND M_店舗仕入先選択.仕入先CD = M_仕入先営業所設定.仕入先CD
                 WHERE M_店舗仕入先選択.店舗CD  <> 0
               ) WK_ﾒｲﾝ
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD     = 0
                   AND 営業所CD   = 0
                   AND 発注曜日   = @intWeekDay
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_企業曜日
            ON WK_ﾒｲﾝ.企業CD      = WK_企業曜日.企業CD
           AND WK_ﾒｲﾝ.仕入先CD    = WK_企業曜日.仕入先CD
           AND WK_ﾒｲﾝ.区分        = WK_企業曜日.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_企業曜日.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 発注曜日   = @intWeekDay
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_営業所曜日
            ON WK_ﾒｲﾝ.企業CD      = WK_営業所曜日.企業CD
           AND WK_ﾒｲﾝ.仕入先CD    = WK_営業所曜日.仕入先CD
           AND WK_ﾒｲﾝ.営業所CD    = WK_営業所曜日.営業所CD
           AND WK_ﾒｲﾝ.区分        = WK_営業所曜日.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_営業所曜日.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 店舗CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 発注曜日   = @intWeekDay
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_店舗曜日
            ON WK_ﾒｲﾝ.企業CD      = WK_店舗曜日.企業CD
           AND WK_ﾒｲﾝ.仕入先CD    = WK_店舗曜日.仕入先CD
           AND WK_ﾒｲﾝ.店舗CD      = WK_店舗曜日.店舗CD
           AND WK_ﾒｲﾝ.区分        = WK_店舗曜日.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_店舗曜日.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 当日納品区分
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 営業所CD    = 0
                   AND 企業CD      = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD = 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_仕入先日付全
            ON WK_ﾒｲﾝ.仕入先CD = WK_仕入先日付全.仕入先CD
           AND WK_ﾒｲﾝ.区分     = WK_仕入先日付全.当日納品区分
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 営業所CD    = 0
                   AND 企業CD      = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD <> 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_仕入先日付
            ON WK_ﾒｲﾝ.仕入先CD    = WK_仕入先日付.仕入先CD
           AND WK_ﾒｲﾝ.区分        = WK_仕入先日付.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_仕入先日付.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 当日納品区分
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 営業所CD    = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD = 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_企業日付全
            ON WK_ﾒｲﾝ.企業CD   = WK_企業日付全.企業CD
           AND WK_ﾒｲﾝ.仕入先CD = WK_企業日付全.仕入先CD
           AND WK_ﾒｲﾝ.区分     = WK_企業日付全.当日納品区分
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 営業所CD    = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD <> 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_企業日付
            ON WK_ﾒｲﾝ.企業CD = WK_企業日付.企業CD
           AND WK_ﾒｲﾝ.仕入先CD = WK_企業日付.仕入先CD
           AND WK_ﾒｲﾝ.区分 = WK_企業日付.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_企業日付.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 営業所CD    = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD = 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_全営業所日付全
                ON WK_ﾒｲﾝ.仕入先CD = WK_全営業所日付全.仕入先CD
               AND WK_ﾒｲﾝ.企業CD   = WK_全営業所日付全.企業CD
               AND WK_ﾒｲﾝ.区分     = WK_全営業所日付全.当日納品区分
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 営業所CD    = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD <> 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_全営業所日付
            ON WK_ﾒｲﾝ.仕入先CD    = WK_全営業所日付.仕入先CD
           AND WK_ﾒｲﾝ.企業CD      = WK_全営業所日付.企業CD
           AND WK_ﾒｲﾝ.区分        = WK_全営業所日付.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_全営業所日付.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 企業CD      = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD = 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_全企営業所日付全
            ON WK_ﾒｲﾝ.仕入先CD = WK_全企営業所日付全.仕入先CD
           AND WK_ﾒｲﾝ.営業所CD = WK_全企営業所日付全.営業所CD
           AND WK_ﾒｲﾝ.区分     = WK_全企営業所日付全.当日納品区分
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 企業CD      = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD <> 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_全企営業所日付
            ON WK_ﾒｲﾝ.仕入先CD    = WK_全企営業所日付.仕入先CD
           AND WK_ﾒｲﾝ.営業所CD    = WK_全企営業所日付.営業所CD
           AND WK_ﾒｲﾝ.区分        = WK_全企営業所日付.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_全企営業所日付.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD = 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_営業所日付全
            ON WK_ﾒｲﾝ.企業CD   = WK_営業所日付全.企業CD
           AND WK_ﾒｲﾝ.仕入先CD = WK_営業所日付全.仕入先CD
           AND WK_ﾒｲﾝ.営業所CD = WK_営業所日付全.営業所CD
           AND WK_ﾒｲﾝ.区分     = WK_営業所日付全.当日納品区分
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 営業所CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 店舗CD      = 0
                   AND 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD <> 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_営業所日付
            ON WK_ﾒｲﾝ.企業CD      = WK_営業所日付.企業CD
           AND WK_ﾒｲﾝ.仕入先CD    = WK_営業所日付.仕入先CD
           AND WK_ﾒｲﾝ.営業所CD    = WK_営業所日付.営業所CD
           AND WK_ﾒｲﾝ.区分        = WK_営業所日付.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_営業所日付.配送ﾊﾟﾀｰﾝCD
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 店舗CD
                     , 当日納品区分
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD = 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_店舗日付全
            ON WK_ﾒｲﾝ.企業CD = WK_店舗日付全.企業CD
           AND WK_ﾒｲﾝ.仕入先CD = WK_店舗日付全.仕入先CD
           AND WK_ﾒｲﾝ.店舗CD = WK_店舗日付全.店舗CD
           AND WK_ﾒｲﾝ.区分 = WK_店舗日付全.当日納品区分
          LEFT JOIN
               (SELECT 企業CD
                     , 仕入先CD
                     , 店舗CD
                     , 当日納品区分
                     , 配送ﾊﾟﾀｰﾝCD
                     , 発注締時間
                  FROM M_発注締時間 WITH(NOLOCK)
                 WHERE 発注日      = @varHacchuDate
                   AND 配送ﾊﾟﾀｰﾝCD <> 99999
                   AND ﾕｰｻﾞID <> 'GJF280'
               ) WK_店舗日付
            ON WK_ﾒｲﾝ.企業CD      = WK_店舗日付.企業CD
           AND WK_ﾒｲﾝ.仕入先CD    = WK_店舗日付.仕入先CD
           AND WK_ﾒｲﾝ.店舗CD      = WK_店舗日付.店舗CD
           AND WK_ﾒｲﾝ.区分        = WK_店舗日付.当日納品区分
           AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_店舗日付.配送ﾊﾟﾀｰﾝCD
       ) WK_MAIN
 WHERE NOT EXISTS
       (SELECT 'X'
          FROM H_締準備F
         WHERE WK_MAIN.仕入先CD    = H_締準備F.仕入先CD
           AND WK_MAIN.企業CD      = H_締準備F.企業CD
           AND WK_MAIN.店舗CD      = H_締準備F.店舗CD
           AND WK_MAIN.配送ﾊﾟﾀｰﾝCD = H_締準備F.配送ﾊﾟﾀｰﾝCD
           AND WK_MAIN.発注日      = H_締準備F.発注日
           AND WK_MAIN.締時間      = H_締準備F.締時間
       )


IF @@error <> 0 GOTO Error_RollBack

/* コミット */
COMMIT TRANSACTION

/* 正常終了 */
RETURN 0

/* エラー時処理 */
Error_RollBack:
    /* ロールバック */
    ROLLBACK TRANSACTION
    /* 異常終了*/
    RETURN 1


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


