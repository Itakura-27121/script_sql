if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_M_勤怠データ_DL六適用区分_変換設定_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_M_勤怠データ_DL六適用区分_変換設定_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_M_勤怠データ_DL六適用区分_変換設定_作成
     @varCreateDate             varchar(26)
    ,@varAspitID                nvarchar(60)
    ,@varTargetDateShain_From   varchar(10)
    ,@varTargetDateShain_To     varchar(10)
    ,@varTargetDatePA_From      varchar(10)
    ,@varTargetDatePA_To        varchar(10)
    ,@intDisplayTenpoKubun      int
    ,@bitEmploeeKubun_Shain     bit
    ,@bitEmploeeKubun_PartTime  bit
    ,@bitEmploeeKubun_Arbeit    bit
    ,@bitRetireeDisplay         bit
    ,@numEmployeeCode_From      numeric(9, 0)
    ,@numEmployeeCode_To        numeric(9, 0)
    ,@varEmployeeName           nvarchar(20)
    ,@intEmployeeName_Method    int
    ,@numKanriKubunKigyoCode_1  numeric(8, 0)
    ,@numKanriKubunCode_1       numeric(2, 0)
    ,@numKanriKubunKigyoCode_2  numeric(8, 0)
    ,@numKanriKubunCode_2       numeric(2, 0)
    ,@numKanriKubunKigyoCode_3  numeric(8, 0)
    ,@numKanriKubunCode_3       numeric(2, 0)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PB_W_DL_M_勤怠データ_DL六適用区分_変換設定_作成]
 *  機能概要    : M_勤怠データ_DL六適用区分_変換設定のデータをW_DL_M_勤怠データ_DL六適用区分_変換設定へ登録
 *  引数        : @varCreateDate            : 作成日時
 *              : @varAspitID               : AspitID
 *              : @varTargetDateShain_From  : 対象期間(社員)From
 *              : @varTargetDateShain_To    : 対象期間(社員)To
 *              : @varTargetDatePA_From     : 対象期間(PA)From
 *              : @varTargetDatePA_To       : 対象期間(PA)To
 *              : @intDisplayTenpoKubun     : 表示対象店舗（1:現在の所属の店舗、2:入力実績の店舗）
 *              : @bitEmploeeKubun_Shain    : 従業員区分_社員
 *              : @bitEmploeeKubun_PartTime : 従業員区分_パート
 *              : @bitEmploeeKubun_Arbeit   : 従業員区分_アルバイト
 *              : @bitRetireeDisplay        : 退職者抽出
 *              : @numEmployeeCode_From     : 従業員CD_From
 *              : @numEmployeeCode_To       : 従業員CD_To
 *              : @varEmployeeName          : 氏名
 *              : @intEmployeeName_Method   : 氏名_指定方法（1:部分一致、2:完全一致、3:前方一致、4:後方一致）
 *              : @numKanriKubunKigyoCode_1 : 管理区分・企業CD（1つ目）
 *              : @numKanriKubunCode_1      : 管理区分・管理区分CD（1つ目）
 *              : @numKanriKubunKigyoCode_2 : 管理区分・企業CD（2つ目）
 *              : @numKanriKubunCode_2      : 管理区分・管理区分CD（2つ目）
 *              : @numKanriKubunKigyoCode_3 : 管理区分・企業CD（3つ目）
 *              : @numKanriKubunCode_3      : 管理区分・管理区分CD（3つ目）
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : TBP211.exeから呼び出される前提の引数
 *  更新履歴    : Rev 19.3.22  No.17_089 勤怠大改修PJ_3次（s-682） 新規作成 by 吉村
 *              : 
 ************************************************************************/
    DECLARE @sqlQuery               NVARCHAR(MAX)   -- SQL文
    DECLARE @sqlParmDef             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @varEmployeeNameLike    NVARCHAR(22)    -- 氏名(LIKE検索用)
    
    -- 事前削除
    DELETE FROM [W_DL_M_勤怠データ_DL六適用区分_変換設定]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- W_DL_M_勤怠データ_DL六適用区分_変換設定へ登録
    -- ※[B_勤怠実績締集計F].[店舗CD]=0は過去データなので標準設定、それ以外は店舗設定＞企業設定＞標準設定の順で適用
    INSERT INTO [W_DL_M_勤怠データ_DL六適用区分_変換設定] 
    (
         [作成日時]
        ,[AspitID]
        ,[企業CD]
        ,[店舗CD]
        ,[適用区分1]
        ,[適用区分2]
        ,[適用区分3]
        ,[適用区分4]
        ,[適用区分5]
        ,[適用区分6]
    ) 
    SELECT
         選択店舗.[作成日時]
        ,選択店舗.[AspitID]
        ,選択店舗.[企業CD]
        ,選択店舗.[店舗CD]
        ,CASE WHEN 選択店舗.[店舗CD] = 0 THEN 標準設定.[適用区分1] ELSE (CASE WHEN 店舗設定.[店舗CD] > 0 THEN 店舗設定.[適用区分1] ELSE (CASE WHEN 企業設定.[企業CD] > 0 THEN 企業設定.[適用区分1] ELSE 標準設定.[適用区分1] END) END) END AS [適用区分1]
        ,CASE WHEN 選択店舗.[店舗CD] = 0 THEN 標準設定.[適用区分2] ELSE (CASE WHEN 店舗設定.[店舗CD] > 0 THEN 店舗設定.[適用区分2] ELSE (CASE WHEN 企業設定.[企業CD] > 0 THEN 企業設定.[適用区分2] ELSE 標準設定.[適用区分2] END) END) END AS [適用区分2]
        ,CASE WHEN 選択店舗.[店舗CD] = 0 THEN 標準設定.[適用区分3] ELSE (CASE WHEN 店舗設定.[店舗CD] > 0 THEN 店舗設定.[適用区分3] ELSE (CASE WHEN 企業設定.[企業CD] > 0 THEN 企業設定.[適用区分3] ELSE 標準設定.[適用区分3] END) END) END AS [適用区分3]
        ,CASE WHEN 選択店舗.[店舗CD] = 0 THEN 標準設定.[適用区分4] ELSE (CASE WHEN 店舗設定.[店舗CD] > 0 THEN 店舗設定.[適用区分4] ELSE (CASE WHEN 企業設定.[企業CD] > 0 THEN 企業設定.[適用区分4] ELSE 標準設定.[適用区分4] END) END) END AS [適用区分4]
        ,CASE WHEN 選択店舗.[店舗CD] = 0 THEN 標準設定.[適用区分5] ELSE (CASE WHEN 店舗設定.[店舗CD] > 0 THEN 店舗設定.[適用区分5] ELSE (CASE WHEN 企業設定.[企業CD] > 0 THEN 企業設定.[適用区分5] ELSE 標準設定.[適用区分5] END) END) END AS [適用区分5]
        ,CASE WHEN 選択店舗.[店舗CD] = 0 THEN 標準設定.[適用区分6] ELSE (CASE WHEN 店舗設定.[店舗CD] > 0 THEN 店舗設定.[適用区分6] ELSE (CASE WHEN 企業設定.[企業CD] > 0 THEN 企業設定.[適用区分6] ELSE 標準設定.[適用区分6] END) END) END AS [適用区分6]
     FROM 
     (SELECT DISTINCT
             [作成日時]
            ,[AspitID]
            ,[企業CD]
            ,[店舗CD]
        FROM [W_DL_B_勤怠実績締集計F]
       WHERE [作成日時] = @varCreateDate
         AND [AspitID] = @varAspitID
     ) AS 選択店舗
    INNER JOIN [M_勤怠データ_DL六適用区分_変換設定]
       AS 標準設定 WITH(NOLOCK)
       ON 標準設定.[企業CD] = 0
      AND 標準設定.[店舗CD] = 0
     LEFT JOIN [M_勤怠データ_DL六適用区分_変換設定]
       AS 企業設定 WITH(NOLOCK)
       ON 企業設定.[企業CD] = 選択店舗.[企業CD]
      AND 企業設定.[店舗CD] = 0
     LEFT JOIN [M_勤怠データ_DL六適用区分_変換設定]
       AS 店舗設定 WITH(NOLOCK)
       ON 店舗設定.[企業CD] = 選択店舗.[企業CD]
      AND 店舗設定.[店舗CD] = 選択店舗.[店舗CD]
    
    IF @@error = 0
    BEGIN
        RETURN 0
    END
    ELSE
    BEGIN
        RETURN -1
    END
    
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
