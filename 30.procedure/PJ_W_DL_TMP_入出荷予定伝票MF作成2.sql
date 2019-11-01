if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_W_DL_TMP_入出荷予定伝票MF作成2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PJ_W_DL_TMP_入出荷予定伝票MF作成2]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PJ_W_DL_TMP_入出荷予定伝票MF作成2
     @varAspitId                nvarchar(60)
    ,@varCreateDateTime         nvarchar(19)
    ,@numPatternCode            numeric(5,0)
    ,@numStartup                numeric(1,0)
    ,@numFTPShoriFlag           numeric(1, 0)
    ,@varDateColName            nvarchar(50)
    ,@varTargetDateFrom         varchar(10)
    ,@varTargetDateTo           varchar(10)
    ,@varTargetShimeTimeFrom    varchar(5)
    ,@varTargetShimeTimeTo      varchar(5)
    ,@varOutputBeginDate        varchar(10)
    ,@numShiiresakiCode         numeric(8, 0)
    ,@numExistsEigyosho         numeric(1, 0)
    ,@numExistsKigyo            numeric(1, 0)
    ,@numExistsTenpo            numeric(1, 0)
    ,@numExistsBumon            numeric(1, 0)
    ,@numExistsHaisouPattern    numeric(1, 0)
    ,@numShokuzaiCodeKubun      numeric(1, 0)
    ,@varShokuzaiCodeFrom       varchar(13)
    ,@varShokuzaiCodeTo         varchar(13)
    ,@numExistsShokuzaiCode     numeric(1, 0)
    ,@varShokuzaiName           varchar(50)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PJ_W_DL_TMP_入出荷予定伝票MF作成2]
 *  機能概要    : TMP_入出荷予定伝票MFのデータをW_DL_TMP_入出荷予定伝票MFへ登録
 *  引数        : @varAspitId               : AspitID
 *              : @varCreateDateTime        : 作成日時
 *              : @numPatternCode           : パターンCD
 *              : @numStartup               : 起動タイプ
 *              : @numFTPShoriFlag          : 即受追加_FTP処理フラグ（0:未処理、1:処理済み）
 *              : @varDateColName           : 対象期間項目名
 *              : @varTargetDateFrom        : 対象期間From
 *              : @varTargetDateTo          : 対象期間To
 *              : @varShimeTimeFrom         : 締時間From
 *              : @varShimeTimeTo           : 締時間To
 *              : @varOutputBeginDate       : 出力対象開始日
 *              : @numShiiresakiCode        : 指定仕入先CD（0:指定無し、起動タイプ:3の場合のみ引数の仕入先CDをセット）
 *              : @numExistsEigyosho        : 選択営業所有無
 *              : @numExistsKigyo           : 選択企業有無
 *              : @numExistsTenpo           : 選択店舗有無
 *              : @numExistsBumon           : 選択部門有無
 *              : @numExistsHaisouPattern   : 選択配送ﾊﾟﾀｰﾝ有無
 *              : @numShokuzaiCodeKubun     : 食材コード指定区分
 *              : @varShokuzaiCodeFrom      : 食材コードFrom
 *              : @varShokuzaiCodeTo        : 食材コードTo
 *              : @numExistsShokuzaiCode    : 複数選択食材コード有無
 *              : @varShokuzaiName          : 食材名
 *  戻り値      : なし
 *  備考        : 
 *  更新履歴    : Rev 18.5.29  No.18_029 【ウオクニ様対応含む】使用日対応(s-856)・新規作成 by 吉村
 ************************************************************************/
    
    -- ワーク更新
    -- ・[M_企業食材].[自社管理項目]及び、[MNT_発注書兼納品書ｺﾒﾝﾄ]の項目
    UPDATE [W_DL_TMP_入出荷予定伝票MF] SET
     [自社管理項目] = TMP.自社管理項目
    ,[納品日時ｺﾒﾝﾄ] = TMP.納品日時ｺﾒﾝﾄ
    ,[支払期日ｺﾒﾝﾄ] = TMP.支払期日ｺﾒﾝﾄ
    ,[支払方法ｺﾒﾝﾄ] = TMP.支払方法ｺﾒﾝﾄ
    ,[注記ｺﾒﾝﾄ1] = TMP.注記ｺﾒﾝﾄ1
    ,[注記ｺﾒﾝﾄ2] = TMP.注記ｺﾒﾝﾄ2
    ,[受領検品企業名ｺﾒﾝﾄ] = TMP.受領検品企業名ｺﾒﾝﾄ
    ,[回覧順ｺﾒﾝﾄ] = TMP.回覧順ｺﾒﾝﾄ
    ,[回覧順控ｺﾒﾝﾄ] = TMP.回覧順控ｺﾒﾝﾄ
    ,[帳表保管ｺﾒﾝﾄ] = TMP.帳表保管ｺﾒﾝﾄ
     FROM 
    (SELECT
     MF.[作成日時]
    ,MF.[AspitID]
    ,MF.[ﾊﾟﾀｰﾝCD]
    ,MF.[企業CD]
    ,MF.[企業伝票番号]
    ,MF.[行番号]
    ,[M_企業食材].[自社管理項目]
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[納品日時ｺﾒﾝﾄ], '') AS 納品日時ｺﾒﾝﾄ
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[支払期日ｺﾒﾝﾄ], '') AS 支払期日ｺﾒﾝﾄ
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[支払方法ｺﾒﾝﾄ], '') AS 支払方法ｺﾒﾝﾄ
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[注記ｺﾒﾝﾄ1], '') AS 注記ｺﾒﾝﾄ1
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[注記ｺﾒﾝﾄ2], '') AS 注記ｺﾒﾝﾄ2
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[受領検品企業名ｺﾒﾝﾄ], '') AS 受領検品企業名ｺﾒﾝﾄ
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[回覧順ｺﾒﾝﾄ], '') AS 回覧順ｺﾒﾝﾄ
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[回覧順控ｺﾒﾝﾄ], '') AS 回覧順控ｺﾒﾝﾄ
    ,ISNULL([MNT_発注書兼納品書ｺﾒﾝﾄ].[帳表保管ｺﾒﾝﾄ], '') AS 帳表保管ｺﾒﾝﾄ
     FROM [W_DL_TMP_入出荷予定伝票MF] AS MF
     LEFT JOIN [M_企業食材] WITH(NOLOCK)
       ON [M_企業食材].[企業CD] = MF.[企業CD]
      AND [M_企業食材].[企業食材CD] = MF.[企業食材CD]
     LEFT JOIN [MNT_発注書兼納品書ｺﾒﾝﾄ] WITH(NOLOCK)
       ON [MNT_発注書兼納品書ｺﾒﾝﾄ].[企業CD] = MF.[企業CD]
     WHERE MF.[作成日時] = @varCreateDateTime
       AND MF.[AspitID] = @varAspitId
       AND MF.[ﾊﾟﾀｰﾝCD] = @numPatternCode
    ) AS TMP
     WHERE [W_DL_TMP_入出荷予定伝票MF].[作成日時] = TMP.[作成日時]
     AND [W_DL_TMP_入出荷予定伝票MF].[AspitID] = TMP.[AspitID]
     AND [W_DL_TMP_入出荷予定伝票MF].[ﾊﾟﾀｰﾝCD] = TMP.[ﾊﾟﾀｰﾝCD]
     AND [W_DL_TMP_入出荷予定伝票MF].[企業CD] = TMP.[企業CD]
     AND [W_DL_TMP_入出荷予定伝票MF].[企業伝票番号] = TMP.[企業伝票番号]
     AND [W_DL_TMP_入出荷予定伝票MF].[行番号] = TMP.[行番号]
    
    -- ・[企業伝票番号]単位の更新
    UPDATE [W_DL_TMP_入出荷予定伝票MF] SET
     [仕入数量合計] = TMP.仕入数量合計
    ,[店舗仕入金額合計] = TMP.店舗仕入金額合計
     FROM 
    (SELECT
     WORK.[作成日時]
    ,WORK.[AspitID]
    ,WORK.[ﾊﾟﾀｰﾝCD]
    ,WORK.[企業CD]
    ,WORK.[企業伝票番号]
    ,SUM(WORK.仕入数量) AS 仕入数量合計
    ,SUM(WORK.店舗仕入金額) AS 店舗仕入金額合計
     FROM [W_DL_TMP_入出荷予定伝票MF] AS WORK
     WHERE WORK.[作成日時] = @varCreateDateTime
       AND WORK.[AspitID] = @varAspitId
       AND WORK.[ﾊﾟﾀｰﾝCD] = @numPatternCode
     GROUP BY
     WORK.[作成日時]
    ,WORK.[AspitID]
    ,WORK.[ﾊﾟﾀｰﾝCD]
    ,WORK.[企業CD]
    ,WORK.[企業伝票番号]
    ) AS TMP
     WHERE [W_DL_TMP_入出荷予定伝票MF].[作成日時] = TMP.[作成日時]
     AND [W_DL_TMP_入出荷予定伝票MF].[AspitID] = TMP.[AspitID]
     AND [W_DL_TMP_入出荷予定伝票MF].[ﾊﾟﾀｰﾝCD] = TMP.[ﾊﾟﾀｰﾝCD]
     AND [W_DL_TMP_入出荷予定伝票MF].[企業CD] = TMP.[企業CD]
     AND [W_DL_TMP_入出荷予定伝票MF].[企業伝票番号] = TMP.[企業伝票番号]
    
    -- ・[発注書兼納品書番号]単位の更新
    UPDATE [W_DL_TMP_入出荷予定伝票MF] SET
     [発注書兼納品書合計金額] = TMP.発注書兼納品書合計金額
    ,[発注書兼納品書明細数] = TMP.発注書兼納品書明細数
     FROM 
    (SELECT
     WORK.[作成日時]
    ,WORK.[AspitID]
    ,WORK.[ﾊﾟﾀｰﾝCD]
    ,WORK.[企業CD]
    ,WORK.[発注書兼納品書番号]
    ,SUM(WORK.店舗仕入金額) AS 発注書兼納品書合計金額
    ,COUNT(*) AS 発注書兼納品書明細数
     FROM [W_DL_TMP_入出荷予定伝票MF] AS WORK
     WHERE WORK.[作成日時] = @varCreateDateTime
       AND WORK.[AspitID] = @varAspitId
       AND WORK.[ﾊﾟﾀｰﾝCD] = @numPatternCode
     GROUP BY
     WORK.[作成日時]
    ,WORK.[AspitID]
    ,WORK.[ﾊﾟﾀｰﾝCD]
    ,WORK.[企業CD]
    ,WORK.[発注書兼納品書番号]
    ) AS TMP
     WHERE [W_DL_TMP_入出荷予定伝票MF].[作成日時] = TMP.[作成日時]
     AND [W_DL_TMP_入出荷予定伝票MF].[AspitID] = TMP.[AspitID]
     AND [W_DL_TMP_入出荷予定伝票MF].[ﾊﾟﾀｰﾝCD] = TMP.[ﾊﾟﾀｰﾝCD]
     AND [W_DL_TMP_入出荷予定伝票MF].[企業CD] = TMP.[企業CD]
     AND [W_DL_TMP_入出荷予定伝票MF].[発注書兼納品書番号] = TMP.[発注書兼納品書番号]

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
