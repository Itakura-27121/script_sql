if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_W_DL_TMP_入出荷予定伝票HF作成2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PJ_W_DL_TMP_入出荷予定伝票HF作成2]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PJ_W_DL_TMP_入出荷予定伝票HF作成2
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
 *  オブジェクト: [PJ_W_DL_TMP_入出荷予定伝票HF作成2]
 *  機能概要    : TMP_入出荷予定伝票HFのデータをW_DL_TMP_入出荷予定伝票HFへ登録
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
    UPDATE [W_DL_TMP_入出荷予定伝票HF] SET
     [企業名称_取引設定考慮] = TMP.企業名称
    ,[店舗名称_取引設定考慮] = TMP.店舗名称
    ,[仕入先名称_取引設定考慮] = TMP.仕入先名称
    ,[営業所名称_取引設定考慮] = TMP.営業所名称
     FROM 
    (SELECT
     HF.[作成日時]
    ,HF.[AspitID]
    ,HF.[ﾊﾟﾀｰﾝCD]
    ,HF.[企業CD]
    ,HF.[企業伝票番号]
    ,CASE WHEN [M_取引設定].[企業表示区分] = 0
     THEN ''
     ELSE
      CASE WHEN [M_取引設定].[FCｵｰﾅｰ企業名称表示区分] = 1 AND [M_店舗].[FCｵｰﾅｰ企業CD] > 0
      THEN FC企業.[企業名称]
      ELSE ISNULL(NULLIF([M_取引設定].[企業表示名称] , ''), HF.[企業名称])
      END
     END AS 企業名称
    ,CASE WHEN [M_取引設定].[企業表示区分] = 0
     THEN ''
     ELSE HF.[店舗名称]
     END AS 店舗名称
    ,CASE WHEN [M_取引設定].[自社表示区分] = 0
     THEN ''
     ELSE ISNULL(NULLIF([M_取引設定].[自社表示名称] , ''), HF.[仕入先名称])
     END AS 仕入先名称
    ,CASE WHEN [M_取引設定].[自社表示区分] = 0
     THEN ''
     ELSE HF.[仕入先営業所名称]
     END AS 営業所名称
     FROM [W_DL_TMP_入出荷予定伝票HF] AS HF
     LEFT JOIN [M_取引設定] WITH(NOLOCK)
       ON [M_取引設定].[企業CD] = HF.[企業CD]
      AND [M_取引設定].[仕入先CD] = HF.[仕入先CD]
     LEFT JOIN [M_店舗] WITH(NOLOCK)
       ON [M_店舗].[企業CD] = HF.[企業CD]
      AND [M_店舗].[店舗CD] = HF.[店舗CD]
     LEFT JOIN [M_企業] AS FC企業 WITH(NOLOCK)
       ON FC企業.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
     WHERE HF.[作成日時] = @varCreateDateTime
       AND HF.[AspitID] = @varAspitId
       AND HF.[ﾊﾟﾀｰﾝCD] = @numPatternCode
    ) AS TMP
     WHERE [W_DL_TMP_入出荷予定伝票HF].[作成日時] = TMP.[作成日時]
     AND [W_DL_TMP_入出荷予定伝票HF].[AspitID] = TMP.[AspitID]
     AND [W_DL_TMP_入出荷予定伝票HF].[ﾊﾟﾀｰﾝCD] = TMP.[ﾊﾟﾀｰﾝCD]
     AND [W_DL_TMP_入出荷予定伝票HF].[企業CD] = TMP.[企業CD]
     AND [W_DL_TMP_入出荷予定伝票HF].[企業伝票番号] = TMP.[企業伝票番号]

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
