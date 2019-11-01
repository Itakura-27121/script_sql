if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ取得_MAIL送信_伝票明細単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ取得_MAIL送信_伝票明細単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE [dbo].[PN_データ取得_MAIL送信_伝票明細単位]
     @varSessionId varchar(20)      /* SESSIONID */
    ,@varCreateDate varchar(19)     /* 作成日時 */
    ,@varServerName varchar(20)     /* サーバー名 */
    ,@numThreadIndex numeric(6,0)   /* スレッドINDEX */
    ,@numHacchuMotoShiiresakiCode numeric(8,0)              /* 発注元仕入先CD */
    ,@varHacchuMotoShiiresakiKaikakeDenpyoNo varchar(13)    /* 発注元仕入先買掛伝票番号 */
    ,@varNouhinbiWhenCreatingDenpyo varchar(10)             /* 伝票作成時納品日 */
    ,@numSendToKigyoKubun numeric(1,0)                      /* 送信先企業区分 */
    ,@numSendToKigyoCode numeric(8,0)                       /* 送信先企業CD */
    ,@numSendToTenpoCode numeric(4,0)                       /* 送信先店舗CD */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ取得_MAIL送信_伝票明細単位
 * 機能概要     : 仕入先発注のメール送信用テキストファイル作成用データを取得するプロシージャ（伝票明細単位）
 * 引数         : varSessionId                           : SESSIONID
 *              : varCreateDate                          : 作成日時
 *              : varServerName                          : サーバー名
 *              : numThreadIndex                         : スレッドINDEX
 *              : numHacchuMotoShiiresakiCode            : 発注元仕入先CD
 *              : varHacchuMotoShiiresakiKaikakeDenpyoNo : 発注元仕入先買掛伝票番号
 *              : varNouhinbiWhenCreatingDenpyo          : 伝票作成時納品日
 *              : numSendToKigyoKubun                    : 送信先企業区分
 *              : numSendToKigyoCode                     : 送信先企業CD
 *              : numSendToTenpoCode                     : 送信先店舗CD
 * 戻値         : 取得レコード
 * 備考         : 仕入先受発注情報送信バッチ(TNP030)のメール送信データ取得にて利用している
 *              :   ⇒"メールテンプレートの置換番号"と"SELECTの列番号-1"を一致させること（バッチ内でString.Formatにて置換を行っているため）
 * 更新履歴     : Rev 13.5.8 新規作成 by 鈴木
 *              : Rev 14.8.5 受注確定書一括送信対応 by 鈴木
 ************************************************************************/

SELECT
     --【01】 仕入先ヘッダ、仕切り
       CASE WHEN WK_MAIN.送信内容区分 IN (1, 2)
            --▼伝票単位送信の場合▼ ⇒ 仕切りを表示
            THEN '--------------------------------------------------------' + NCHAR(13) + NCHAR(10)
            --▼上記以外の場合▼
            ELSE CASE WHEN ROW_NUMBER() OVER
                            (PARTITION BY
                                WK_MAIN.発注先仕入先CD
                             ORDER BY
                                WK_MAIN.行番号
                            ) = 1
                      --▽発注先仕入先ブレイク時▽ ⇒ 仕入先ヘッダを表示
                      THEN '━━━━━━━━━━━━━━━━━━━━━━━━━━━━' + NCHAR(13) + NCHAR(10)
                            +
                           M_発注先情報_仕入先マスタ.仕入先名称 + NCHAR(13) + NCHAR(10)
                            +
                           '━━━━━━━━━━━━━━━━━━━━━━━━━━━━' + NCHAR(13) + NCHAR(10)
                      --▽上記以外の場合▽ ⇒ 仕切りを表示
                      ELSE '--------------------------------------------------------' + NCHAR(13) + NCHAR(10)
                  END 
        END 
     
     --【02】 行番号
     , WK_MAIN.行番号
     
     --【03】 商品名称
     , CASE WHEN IsNull(WK_MAIN.発注元仕入先食材CD, '') = '' THEN WK_MAIN.食材名称 ELSE M_食材情報_発注元.食材名 END AS 商品名称
     
     --【04】 規格
     , CASE WHEN IsNull(WK_MAIN.発注元仕入先食材CD, '') = ''
            THEN CASE WHEN WK_MAIN.規格 = '' THEN '' ELSE '【' + WK_MAIN.規格 + '】' END
            ELSE CASE WHEN M_食材情報_発注元.規格 = '' THEN '' ELSE '【' + M_食材情報_発注元.規格 + '】' END
        END AS 規格
     
     --【05】 前回数量_1
     --【06】 前回数量_2
     --【07】 前回数量_3
     , CASE WHEN IsNull(WK_MAIN.前回数量, WK_MAIN.数量) = WK_MAIN.数量 THEN ''   ELSE '(' END AS 前回数量_1
     , CASE WHEN IsNull(WK_MAIN.前回数量, WK_MAIN.数量) = WK_MAIN.数量 THEN NULL ELSE WK_MAIN.前回数量 END AS 前回数量_2
     , CASE WHEN IsNull(WK_MAIN.前回数量, WK_MAIN.数量) = WK_MAIN.数量 THEN ''   ELSE ' >> )' END AS 前回数量_3
     
     --【08】 発注数量
     , WK_MAIN.数量 AS 発注数量
     
     --【09】 単位名称
     , CASE WK_MAIN.単位区分 WHEN 1 THEN 'ケース' WHEN 2 THEN 'バラ' END AS 単位名称

--▼▼▼▼▼ FROM 句 ▼▼▼▼▼
  FROM (SELECT WTN_受発注情報送信対象.送信内容区分
             , WTN_受発注情報送信対象.発注元仕入先CD
             , CASE WHEN WTN_受発注情報送信対象.送信内容区分 IN (1, 2)
                    THEN ROW_NUMBER() OVER
                          (ORDER BY
                              MIN(N_入出荷予定伝票MF.行番号)
                          )
                    ELSE ROW_NUMBER() OVER
                          (ORDER BY
                              N_入出荷予定伝票HF.発注先仕入先CD
                            , N_入出荷予定伝票MF.発注元仕入先食材CD
                            , N_入出荷予定伝票MF_コード無し.企業食材CD
                            , N_入出荷予定伝票MF_コード無し.食材名称
                            , N_入出荷予定伝票MF_コード無し.規格
                            , N_入出荷予定伝票MF_コード無し.入数
                          )
                END AS 行番号
             , N_入出荷予定伝票HF.発注先仕入先CD
             , N_入出荷予定伝票MF.発注元仕入先食材CD
             , N_入出荷予定伝票MF_コード無し.企業食材CD
             , N_入出荷予定伝票MF_コード無し.食材名称
             , N_入出荷予定伝票MF_コード無し.規格
             , N_入出荷予定伝票MF_コード無し.入数
             , N_入出荷予定伝票MF.単位区分
             , SUM(CASE WHEN N_入出荷予定伝票HF.伝票区分 = 1 THEN 1 ELSE -1 END * N_入出荷予定伝票MF.数量) AS 数量
             , SUM(CASE WHEN N_入出荷予定伝票HF.伝票区分 = 1 THEN 1 ELSE -1 END * IsNull(N_入出荷予定伝票MF_受発注情報送信履歴.前回送信時数量, TMP_発注情報.入力発注数)) AS 前回数量

          FROM WTN_受発注情報送信対象
          LEFT JOIN
               N_入出荷予定伝票HF
            ON N_入出荷予定伝票HF.発注元仕入先CD           = WTN_受発注情報送信対象.発注元仕入先CD
           AND N_入出荷予定伝票HF.発注元仕入先買掛伝票番号 = WTN_受発注情報送信対象.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票HF.伝票作成時納品日         = WTN_受発注情報送信対象.伝票作成時納品日
          LEFT JOIN
               N_入出荷予定伝票MF
            ON N_入出荷予定伝票MF.発注元仕入先CD           = N_入出荷予定伝票HF.発注元仕入先CD
           AND N_入出荷予定伝票MF.発注元仕入先買掛伝票番号 = N_入出荷予定伝票HF.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票MF.伝票作成時納品日         = N_入出荷予定伝票HF.伝票作成時納品日
          LEFT JOIN
               N_入出荷予定伝票MF_コード無し
            ON N_入出荷予定伝票MF_コード無し.発注元仕入先CD           = N_入出荷予定伝票MF.発注元仕入先CD
           AND N_入出荷予定伝票MF_コード無し.発注元仕入先買掛伝票番号 = N_入出荷予定伝票MF.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票MF_コード無し.伝票作成時納品日         = N_入出荷予定伝票MF.伝票作成時納品日
           AND N_入出荷予定伝票MF_コード無し.行番号                   = N_入出荷予定伝票MF.行番号
          LEFT JOIN
               N_入出荷予定伝票MF_受発注情報送信履歴
            ON N_入出荷予定伝票MF_受発注情報送信履歴.発注元仕入先CD           = N_入出荷予定伝票MF.発注元仕入先CD
           AND N_入出荷予定伝票MF_受発注情報送信履歴.発注元仕入先買掛伝票番号 = N_入出荷予定伝票MF.発注元仕入先買掛伝票番号
           AND N_入出荷予定伝票MF_受発注情報送信履歴.伝票作成時納品日         = N_入出荷予定伝票MF.伝票作成時納品日
           AND N_入出荷予定伝票MF_受発注情報送信履歴.行番号                   = N_入出荷予定伝票MF.行番号
           AND N_入出荷予定伝票MF_受発注情報送信履歴.送信先企業区分           = WTN_受発注情報送信対象.送信先企業区分
           AND N_入出荷予定伝票MF_受発注情報送信履歴.送信先企業CD             = WTN_受発注情報送信対象.送信先企業CD
           AND N_入出荷予定伝票MF_受発注情報送信履歴.送信先店舗CD             = WTN_受発注情報送信対象.送信先店舗CD

          --▽▽▽▽▽ 発注情報 JOIN ▽▽▽▽▽
          LEFT JOIN
               (SELECT N_発注F.発注元仕入先CD
                     , N_発注F.発注元営業所CD
                     , N_発注F_締履歴.買掛伝票番号
                     , N_発注F_締履歴.行番号
                     , N_発注F.納品日 AS 伝票作成時納品日
                     , SUM(N_発注F.発注数量) AS 入力発注数
                     , MAX(N_発注F.ﾕｰｻﾞID) AS 発注ﾕｰｻﾞID
                  FROM N_発注F
                  LEFT JOIN
                       N_発注F_締履歴
                    ON N_発注F_締履歴.仕入先発注ID = N_発注F.仕入先発注ID
                 GROUP BY
                       N_発注F.発注元仕入先CD
                     , N_発注F.発注元営業所CD
                     , N_発注F_締履歴.買掛伝票番号
                     , N_発注F_締履歴.行番号
                     , N_発注F.納品日
               ) TMP_発注情報
            ON TMP_発注情報.発注元仕入先CD   = N_入出荷予定伝票MF.発注元仕入先CD
           AND TMP_発注情報.買掛伝票番号     = N_入出荷予定伝票MF.発注元仕入先買掛伝票番号
           AND TMP_発注情報.伝票作成時納品日 = N_入出荷予定伝票MF.伝票作成時納品日
           AND TMP_発注情報.行番号           = N_入出荷予定伝票MF.行番号

         WHERE WTN_受発注情報送信対象.SESSIONID                = @varSessionID
           AND WTN_受発注情報送信対象.作成日時                 = @varCreateDate
           AND WTN_受発注情報送信対象.サーバー名               = @varServerName
           AND WTN_受発注情報送信対象.スレッドINDEX            = @numThreadIndex
           AND WTN_受発注情報送信対象.発注元仕入先CD           = @numHacchuMotoShiiresakiCode
           AND WTN_受発注情報送信対象.発注元仕入先買掛伝票番号 = CASE WHEN @varHacchuMotoShiiresakiKaikakeDenpyoNo = '' THEN WTN_受発注情報送信対象.発注元仕入先買掛伝票番号 ELSE @varHacchuMotoShiiresakiKaikakeDenpyoNo END
           AND WTN_受発注情報送信対象.伝票作成時納品日         = CASE WHEN @varNouhinbiWhenCreatingDenpyo          = '' THEN WTN_受発注情報送信対象.伝票作成時納品日         ELSE @varNouhinbiWhenCreatingDenpyo          END
           AND WTN_受発注情報送信対象.送信先企業区分           = @numSendToKigyoKubun
           AND WTN_受発注情報送信対象.送信先企業CD             = @numSendToKigyoCode
           AND WTN_受発注情報送信対象.送信先店舗CD             = @numSendToTenpoCode

         GROUP BY
               WTN_受発注情報送信対象.送信内容区分
             , WTN_受発注情報送信対象.発注元仕入先CD
             , N_入出荷予定伝票HF.発注先仕入先CD
             , N_入出荷予定伝票MF.発注元仕入先食材CD
             , N_入出荷予定伝票MF_コード無し.企業食材CD
             , N_入出荷予定伝票MF_コード無し.食材名称
             , N_入出荷予定伝票MF_コード無し.規格
             , N_入出荷予定伝票MF_コード無し.入数
             , N_入出荷予定伝票MF.単位区分

       ) WK_MAIN
  LEFT JOIN
       M_仕入先 M_発注先情報_仕入先マスタ
    ON M_発注先情報_仕入先マスタ.仕入先CD = WK_MAIN.発注先仕入先CD
  LEFT JOIN
       M_業者食材 M_食材情報_発注元
    ON M_食材情報_発注元.仕入先CD     = WK_MAIN.発注元仕入先CD
   AND M_食材情報_発注元.仕入先食材CD = WK_MAIN.発注元仕入先食材CD

 ORDER BY
       WK_MAIN.行番号


END



GO



