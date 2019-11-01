if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_M_店舗別勤務区分設定_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_M_店舗別勤務区分設定_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_M_店舗別勤務区分設定_作成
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
 *  オブジェクト: [PB_W_DL_M_店舗別勤務区分設定_作成]
 *  機能概要    : M_勤怠基本勤務区分設定のデータをW_DL_M_店舗別勤務区分設定へ登録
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
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 ************************************************************************/
    DECLARE @sqlQuery               NVARCHAR(MAX)   -- SQL文
    DECLARE @sqlParmDef             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @varEmployeeNameLike    NVARCHAR(22)    -- 氏名(LIKE検索用)
    
    -- 事前削除
    DELETE FROM [W_DL_M_店舗別勤務区分設定]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- W_DL_M_店舗別勤務区分設定へ登録
    INSERT INTO [W_DL_M_店舗別勤務区分設定] 
    (
         [作成日時]
        ,[AspitID]
        ,[企業CD]
        ,[店舗CD]
        ,[区分00_名称]
        ,[区分00_種別]
        ,[区分00_分類]
        ,[区分00_略称]
        ,[区分00_掛率]
        ,[区分01_名称]
        ,[区分01_種別]
        ,[区分01_分類]
        ,[区分01_略称]
        ,[区分01_掛率]
        ,[区分02_名称]
        ,[区分02_種別]
        ,[区分02_分類]
        ,[区分02_略称]
        ,[区分02_掛率]
        ,[区分03_名称]
        ,[区分03_種別]
        ,[区分03_分類]
        ,[区分03_略称]
        ,[区分03_掛率]
        ,[区分04_名称]
        ,[区分04_種別]
        ,[区分04_分類]
        ,[区分04_略称]
        ,[区分04_掛率]
        ,[区分05_名称]
        ,[区分05_種別]
        ,[区分05_分類]
        ,[区分05_略称]
        ,[区分05_掛率]
        ,[区分06_名称]
        ,[区分06_種別]
        ,[区分06_分類]
        ,[区分06_略称]
        ,[区分06_掛率]
        ,[区分07_名称]
        ,[区分07_種別]
        ,[区分07_分類]
        ,[区分07_略称]
        ,[区分07_掛率]
        ,[区分08_名称]
        ,[区分08_種別]
        ,[区分08_分類]
        ,[区分08_略称]
        ,[区分08_掛率]
        ,[区分09_名称]
        ,[区分09_種別]
        ,[区分09_分類]
        ,[区分09_略称]
        ,[区分09_掛率]
        ,[区分10_名称]
        ,[区分10_種別]
        ,[区分10_分類]
        ,[区分10_略称]
        ,[区分10_掛率]
        ,[区分11_名称]
        ,[区分11_種別]
        ,[区分11_分類]
        ,[区分11_略称]
        ,[区分11_掛率]
        ,[区分12_名称]
        ,[区分12_種別]
        ,[区分12_分類]
        ,[区分12_略称]
        ,[区分12_掛率]
        ,[区分13_名称]
        ,[区分13_種別]
        ,[区分13_分類]
        ,[区分13_略称]
        ,[区分13_掛率]
        ,[区分14_名称]
        ,[区分14_種別]
        ,[区分14_分類]
        ,[区分14_略称]
        ,[区分14_掛率]
        ,[区分15_名称]
        ,[区分15_種別]
        ,[区分15_分類]
        ,[区分15_略称]
        ,[区分15_掛率]
        ,[区分16_名称]
        ,[区分16_種別]
        ,[区分16_分類]
        ,[区分16_略称]
        ,[区分16_掛率]
        ,[区分17_名称]
        ,[区分17_種別]
        ,[区分17_分類]
        ,[区分17_略称]
        ,[区分17_掛率]
        ,[区分18_名称]
        ,[区分18_種別]
        ,[区分18_分類]
        ,[区分18_略称]
        ,[区分18_掛率]
        ,[区分19_名称]
        ,[区分19_種別]
        ,[区分19_分類]
        ,[区分19_略称]
        ,[区分19_掛率]
        ,[区分20_名称]
        ,[区分20_種別]
        ,[区分20_分類]
        ,[区分20_略称]
        ,[区分20_掛率]
        ,[区分21_名称]
        ,[区分21_種別]
        ,[区分21_分類]
        ,[区分21_略称]
        ,[区分21_掛率]
        ,[区分22_名称]
        ,[区分22_種別]
        ,[区分22_分類]
        ,[区分22_略称]
        ,[区分22_掛率]
        ,[区分23_名称]
        ,[区分23_種別]
        ,[区分23_分類]
        ,[区分23_略称]
        ,[区分23_掛率]
        ,[区分24_名称]
        ,[区分24_種別]
        ,[区分24_分類]
        ,[区分24_略称]
        ,[区分24_掛率]
        ,[区分25_名称]
        ,[区分25_種別]
        ,[区分25_分類]
        ,[区分25_略称]
        ,[区分25_掛率]
        ,[区分26_名称]
        ,[区分26_種別]
        ,[区分26_分類]
        ,[区分26_略称]
        ,[区分26_掛率]
    ) 
    SELECT
         選択店舗.[作成日時]
        ,選択店舗.[AspitID]
        ,選択店舗.[選択企業CD] AS 企業CD
        ,選択店舗.[選択店舗CD] AS 店舗CD
        ,MAX(ISNULL(勤務区分企業固定0.[名称], ISNULL(勤務区分共通0.[名称], ''))) AS 区分00_名称
        ,MAX(ISNULL(勤務区分企業固定0.[種別], ISNULL(勤務区分共通0.[種別], 0)))  AS 区分00_種別
        ,MAX(ISNULL(勤務区分企業固定0.[分類], ISNULL(勤務区分共通0.[分類], 0)))  AS 区分00_分類
        ,MAX(ISNULL(勤務区分企業固定0.[略称], ISNULL(勤務区分共通0.[略称], ''))) AS 区分00_略称
        ,MAX(ISNULL(勤務区分企業固定0.[掛率], ISNULL(勤務区分共通0.[掛率], 0)))  AS 区分00_掛率
        ,MAX(ISNULL(勤務区分企業固定1.[名称], ISNULL(勤務区分共通1.[名称], ''))) AS 区分01_名称
        ,MAX(ISNULL(勤務区分企業固定1.[種別], ISNULL(勤務区分共通1.[種別], 0)))  AS 区分01_種別
        ,MAX(ISNULL(勤務区分企業固定1.[分類], ISNULL(勤務区分共通1.[分類], 0)))  AS 区分01_分類
        ,MAX(ISNULL(勤務区分企業固定1.[略称], ISNULL(勤務区分共通1.[略称], ''))) AS 区分01_略称
        ,MAX(ISNULL(勤務区分企業固定1.[掛率], ISNULL(勤務区分共通1.[掛率], 0)))  AS 区分01_掛率
        ,MAX(ISNULL(勤務区分企業固定2.[名称], ISNULL(勤務区分共通2.[名称], ''))) AS 区分02_名称
        ,MAX(ISNULL(勤務区分企業固定2.[種別], ISNULL(勤務区分共通2.[種別], 0)))  AS 区分02_種別
        ,MAX(ISNULL(勤務区分企業固定2.[分類], ISNULL(勤務区分共通2.[分類], 0)))  AS 区分02_分類
        ,MAX(ISNULL(勤務区分企業固定2.[略称], ISNULL(勤務区分共通2.[略称], ''))) AS 区分02_略称
        ,MAX(ISNULL(勤務区分企業固定2.[掛率], ISNULL(勤務区分共通2.[掛率], 0)))  AS 区分02_掛率
        ,MAX(ISNULL(勤務区分企業固定3.[名称], ISNULL(勤務区分共通3.[名称], ''))) AS 区分03_名称
        ,MAX(ISNULL(勤務区分企業固定3.[種別], ISNULL(勤務区分共通3.[種別], 0)))  AS 区分03_種別
        ,MAX(ISNULL(勤務区分企業固定3.[分類], ISNULL(勤務区分共通3.[分類], 0)))  AS 区分03_分類
        ,MAX(ISNULL(勤務区分企業固定3.[略称], ISNULL(勤務区分共通3.[略称], ''))) AS 区分03_略称
        ,MAX(ISNULL(勤務区分企業固定3.[掛率], ISNULL(勤務区分共通3.[掛率], 0)))  AS 区分03_掛率
        ,MAX(ISNULL(勤務区分企業固定4.[名称], ISNULL(勤務区分共通4.[名称], ''))) AS 区分04_名称
        ,MAX(ISNULL(勤務区分企業固定4.[種別], ISNULL(勤務区分共通4.[種別], 0)))  AS 区分04_種別
        ,MAX(ISNULL(勤務区分企業固定4.[分類], ISNULL(勤務区分共通4.[分類], 0)))  AS 区分04_分類
        ,MAX(ISNULL(勤務区分企業固定4.[略称], ISNULL(勤務区分共通4.[略称], ''))) AS 区分04_略称
        ,MAX(ISNULL(勤務区分企業固定4.[掛率], ISNULL(勤務区分共通4.[掛率], 0)))  AS 区分04_掛率
        ,MAX(ISNULL(勤務区分企業固定5.[名称], ISNULL(勤務区分共通5.[名称], ''))) AS 区分05_名称
        ,MAX(ISNULL(勤務区分企業固定5.[種別], ISNULL(勤務区分共通5.[種別], 0)))  AS 区分05_種別
        ,MAX(ISNULL(勤務区分企業固定5.[分類], ISNULL(勤務区分共通5.[分類], 0)))  AS 区分05_分類
        ,MAX(ISNULL(勤務区分企業固定5.[略称], ISNULL(勤務区分共通5.[略称], ''))) AS 区分05_略称
        ,MAX(ISNULL(勤務区分企業固定5.[掛率], ISNULL(勤務区分共通5.[掛率], 0)))  AS 区分05_掛率
        ,MAX(ISNULL(勤務区分企業固定6.[名称], ISNULL(勤務区分共通6.[名称], ''))) AS 区分06_名称
        ,MAX(ISNULL(勤務区分企業固定6.[種別], ISNULL(勤務区分共通6.[種別], 0)))  AS 区分06_種別
        ,MAX(ISNULL(勤務区分企業固定6.[分類], ISNULL(勤務区分共通6.[分類], 0)))  AS 区分06_分類
        ,MAX(ISNULL(勤務区分企業固定6.[略称], ISNULL(勤務区分共通6.[略称], ''))) AS 区分06_略称
        ,MAX(ISNULL(勤務区分企業固定6.[掛率], ISNULL(勤務区分共通6.[掛率], 0)))  AS 区分06_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 7 THEN 勤務区分.[名称] ELSE '' END) AS 区分07_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 7 THEN 勤務区分.[種別] ELSE 0  END) AS 区分07_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 7 THEN 勤務区分.[分類] ELSE 0  END) AS 区分07_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 7 THEN 勤務区分.[略称] ELSE '' END) AS 区分07_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 7 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分07_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 8 THEN 勤務区分.[名称] ELSE '' END) AS 区分08_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 8 THEN 勤務区分.[種別] ELSE 0  END) AS 区分08_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 8 THEN 勤務区分.[分類] ELSE 0  END) AS 区分08_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 8 THEN 勤務区分.[略称] ELSE '' END) AS 区分08_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 8 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分08_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 9 THEN 勤務区分.[名称] ELSE '' END) AS 区分09_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 9 THEN 勤務区分.[種別] ELSE 0  END) AS 区分09_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 9 THEN 勤務区分.[分類] ELSE 0  END) AS 区分09_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 9 THEN 勤務区分.[略称] ELSE '' END) AS 区分09_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 9 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分09_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 10 THEN 勤務区分.[名称] ELSE '' END) AS 区分10_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 10 THEN 勤務区分.[種別] ELSE 0  END) AS 区分10_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 10 THEN 勤務区分.[分類] ELSE 0  END) AS 区分10_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 10 THEN 勤務区分.[略称] ELSE '' END) AS 区分10_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 10 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分10_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 11 THEN 勤務区分.[名称] ELSE '' END) AS 区分11_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 11 THEN 勤務区分.[種別] ELSE 0  END) AS 区分11_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 11 THEN 勤務区分.[分類] ELSE 0  END) AS 区分11_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 11 THEN 勤務区分.[略称] ELSE '' END) AS 区分11_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 11 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分11_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 12 THEN 勤務区分.[名称] ELSE '' END) AS 区分12_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 12 THEN 勤務区分.[種別] ELSE 0  END) AS 区分12_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 12 THEN 勤務区分.[分類] ELSE 0  END) AS 区分12_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 12 THEN 勤務区分.[略称] ELSE '' END) AS 区分12_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 12 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分12_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 13 THEN 勤務区分.[名称] ELSE '' END) AS 区分13_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 13 THEN 勤務区分.[種別] ELSE 0  END) AS 区分13_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 13 THEN 勤務区分.[分類] ELSE 0  END) AS 区分13_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 13 THEN 勤務区分.[略称] ELSE '' END) AS 区分13_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 13 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分13_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 14 THEN 勤務区分.[名称] ELSE '' END) AS 区分14_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 14 THEN 勤務区分.[種別] ELSE 0  END) AS 区分14_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 14 THEN 勤務区分.[分類] ELSE 0  END) AS 区分14_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 14 THEN 勤務区分.[略称] ELSE '' END) AS 区分14_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 14 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分14_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 15 THEN 勤務区分.[名称] ELSE '' END) AS 区分15_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 15 THEN 勤務区分.[種別] ELSE 0  END) AS 区分15_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 15 THEN 勤務区分.[分類] ELSE 0  END) AS 区分15_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 15 THEN 勤務区分.[略称] ELSE '' END) AS 区分15_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 15 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分15_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 16 THEN 勤務区分.[名称] ELSE '' END) AS 区分16_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 16 THEN 勤務区分.[種別] ELSE 0  END) AS 区分16_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 16 THEN 勤務区分.[分類] ELSE 0  END) AS 区分16_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 16 THEN 勤務区分.[略称] ELSE '' END) AS 区分16_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 16 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分16_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 17 THEN 勤務区分.[名称] ELSE '' END) AS 区分17_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 17 THEN 勤務区分.[種別] ELSE 0  END) AS 区分17_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 17 THEN 勤務区分.[分類] ELSE 0  END) AS 区分17_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 17 THEN 勤務区分.[略称] ELSE '' END) AS 区分17_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 17 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分17_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 18 THEN 勤務区分.[名称] ELSE '' END) AS 区分18_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 18 THEN 勤務区分.[種別] ELSE 0  END) AS 区分18_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 18 THEN 勤務区分.[分類] ELSE 0  END) AS 区分18_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 18 THEN 勤務区分.[略称] ELSE '' END) AS 区分18_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 18 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分18_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 19 THEN 勤務区分.[名称] ELSE '' END) AS 区分19_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 19 THEN 勤務区分.[種別] ELSE 0  END) AS 区分19_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 19 THEN 勤務区分.[分類] ELSE 0  END) AS 区分19_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 19 THEN 勤務区分.[略称] ELSE '' END) AS 区分19_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 19 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分19_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 20 THEN 勤務区分.[名称] ELSE '' END) AS 区分20_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 20 THEN 勤務区分.[種別] ELSE 0  END) AS 区分20_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 20 THEN 勤務区分.[分類] ELSE 0  END) AS 区分20_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 20 THEN 勤務区分.[略称] ELSE '' END) AS 区分20_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 20 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分20_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 21 THEN 勤務区分.[名称] ELSE '' END) AS 区分21_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 21 THEN 勤務区分.[種別] ELSE 0  END) AS 区分21_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 21 THEN 勤務区分.[分類] ELSE 0  END) AS 区分21_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 21 THEN 勤務区分.[略称] ELSE '' END) AS 区分21_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 21 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分21_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 22 THEN 勤務区分.[名称] ELSE '' END) AS 区分22_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 22 THEN 勤務区分.[種別] ELSE 0  END) AS 区分22_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 22 THEN 勤務区分.[分類] ELSE 0  END) AS 区分22_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 22 THEN 勤務区分.[略称] ELSE '' END) AS 区分22_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 22 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分22_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 23 THEN 勤務区分.[名称] ELSE '' END) AS 区分23_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 23 THEN 勤務区分.[種別] ELSE 0  END) AS 区分23_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 23 THEN 勤務区分.[分類] ELSE 0  END) AS 区分23_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 23 THEN 勤務区分.[略称] ELSE '' END) AS 区分23_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 23 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分23_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 24 THEN 勤務区分.[名称] ELSE '' END) AS 区分24_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 24 THEN 勤務区分.[種別] ELSE 0  END) AS 区分24_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 24 THEN 勤務区分.[分類] ELSE 0  END) AS 区分24_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 24 THEN 勤務区分.[略称] ELSE '' END) AS 区分24_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 24 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分24_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 25 THEN 勤務区分.[名称] ELSE '' END) AS 区分25_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 25 THEN 勤務区分.[種別] ELSE 0  END) AS 区分25_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 25 THEN 勤務区分.[分類] ELSE 0  END) AS 区分25_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 25 THEN 勤務区分.[略称] ELSE '' END) AS 区分25_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 25 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分25_掛率
        ,MAX(CASE WHEN 勤務区分.[区分] = 26 THEN 勤務区分.[名称] ELSE '' END) AS 区分26_名称
        ,MAX(CASE WHEN 勤務区分.[区分] = 26 THEN 勤務区分.[種別] ELSE 0  END) AS 区分26_種別
        ,MAX(CASE WHEN 勤務区分.[区分] = 26 THEN 勤務区分.[分類] ELSE 0  END) AS 区分26_分類
        ,MAX(CASE WHEN 勤務区分.[区分] = 26 THEN 勤務区分.[略称] ELSE '' END) AS 区分26_略称
        ,MAX(CASE WHEN 勤務区分.[区分] = 26 THEN 勤務区分.[掛率] ELSE 0  END) AS 区分26_掛率
     FROM [W_抽出条件_選択店舗] AS 選択店舗
     LEFT JOIN [M_店舗] WITH(NOLOCK)
       ON [M_店舗].[企業CD] = 選択店舗.[選択企業CD]
      AND [M_店舗].[店舗CD] = 選択店舗.[選択店舗CD]
     LEFT JOIN [M_企業修正]
       AS FC判定用企業修正 WITH(NOLOCK)
       ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
      AND FC判定用企業修正.FC店舗設定 = 1
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分 WITH(NOLOCK)
       ON 勤務区分.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分.[区分] >= 7
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定0 WITH(NOLOCK)
       ON 勤務区分企業固定0.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定0.[区分] = 0
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定1 WITH(NOLOCK)
       ON 勤務区分企業固定1.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定1.[区分] = 1
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定2 WITH(NOLOCK)
       ON 勤務区分企業固定2.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定2.[区分] = 2
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定3 WITH(NOLOCK)
       ON 勤務区分企業固定3.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定3.[区分] = 3
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定4 WITH(NOLOCK)
       ON 勤務区分企業固定4.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定4.[区分] = 4
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定5 WITH(NOLOCK)
       ON 勤務区分企業固定5.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定5.[区分] = 5
     LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
       AS 勤務区分企業固定6 WITH(NOLOCK)
       ON 勤務区分企業固定6.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [M_店舗].[企業CD])
      AND 勤務区分企業固定6.[区分] = 6
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通0 WITH(NOLOCK)
       ON 勤務区分共通0.[企業CD] = 0
      AND 勤務区分共通0.[区分] = 0
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通1 WITH(NOLOCK)
       ON 勤務区分共通1.[企業CD] = 0
      AND 勤務区分共通1.[区分] = 1
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通2 WITH(NOLOCK)
       ON 勤務区分共通2.[企業CD] = 0
      AND 勤務区分共通2.[区分] = 2
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通3 WITH(NOLOCK)
       ON 勤務区分共通3.[企業CD] = 0
      AND 勤務区分共通3.[区分] = 3
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通4 WITH(NOLOCK)
       ON 勤務区分共通4.[企業CD] = 0
      AND 勤務区分共通4.[区分] = 4
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通5 WITH(NOLOCK)
       ON 勤務区分共通5.[企業CD] = 0
      AND 勤務区分共通5.[区分] = 5
     LEFT JOIN [M_勤怠基本勤務区分設定]
       AS 勤務区分共通6 WITH(NOLOCK)
       ON 勤務区分共通6.[企業CD] = 0
      AND 勤務区分共通6.[区分] = 6
    WHERE 選択店舗.[作成日時] = @varCreateDate
      AND 選択店舗.[AspitID] = @varAspitID
    GROUP BY
         選択店舗.[作成日時]
        ,選択店舗.[AspitID]
        ,選択店舗.[選択企業CD]
        ,選択店舗.[選択店舗CD]
    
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
