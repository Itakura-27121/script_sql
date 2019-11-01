if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_WZ_年月日_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_WZ_年月日_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_WZ_年月日_作成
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
 *  オブジェクト: [PB_WZ_年月日_作成]
 *  機能概要    : Z_年月日のデータをWZ_年月日へ登録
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
    DECLARE @varTargetDate_From nvarchar(10)
    DECLARE @varTargetDate_To   nvarchar(10)
    
    --年月日(From)
    If @varTargetDateShain_From < @varTargetDatePA_From
        SET @varTargetDate_From = @varTargetDateShain_From
    ELSE
        SET @varTargetDate_From = @varTargetDatePA_From
    
    --年月日(To)
    If @varTargetDateShain_To > @varTargetDatePA_To
        SET @varTargetDate_To = @varTargetDateShain_To
    ELSE
        SET @varTargetDate_To = @varTargetDatePA_To
    
    -- 事前削除
    DELETE FROM [WZ_年月日]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- WZ_年月日へ登録
    INSERT INTO [WZ_年月日]
    (
         [作成日時]
        ,[AspitID]
        ,[年月日]
        ,[曜日区分]
        ,[休日区分]
        ,[休日前区分]
    )
    SELECT
         @varCreateDate AS 作成日時
        ,@varAspitID AS AspitID
        ,[年月日]
        ,[曜日区分]
        ,[休日区分]
        ,[休日前区分]
     FROM [Z_年月日] WITH(NOLOCK)
    WHERE [年月日] BETWEEN @varTargetDate_From AND @varTargetDate_To
    
    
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
