if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_M_月度別社員履歴_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_M_月度別社員履歴_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_M_月度別社員履歴_作成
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
 *  オブジェクト: [PB_W_DL_M_月度別社員履歴_作成]
 *  機能概要    : M_月度別社員履歴のデータをW_DL_M_月度別社員履歴へ登録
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
 *  更新履歴    : Rev 24.9.24  V2A9-866 「勤怠データダウンロード.勤怠実績なし」の仕様変更（s-1267）新規作成 by 川上
 *              : Rev 24.12.3  【保守対応】V2A9-1172 help-12886 勤怠データDL　「時間切れ」でDLできない by 末永
 ************************************************************************/

    --必要な月度別社員履歴データを漏れなく取得するため、必要最小限の期間でワークテーブルに登録。
	DECLARE @varTargetGetsudo_From varchar(7)
    DECLARE @varTargetGetsudo_To   varchar(7)
    
    --月度(From)
    If @varTargetDateShain_From < @varTargetDatePA_From
        SET @varTargetGetsudo_From = LEFT(CONVERT(varchar(10),DateAdd(month, -1, @varTargetDateShain_From),111), 7)		
    ELSE
        SET @varTargetGetsudo_From = LEFT(CONVERT(varchar(10),DateAdd(month, -1, @varTargetDatePA_From),111), 7)	
    
    --月度(To)
    If @varTargetDateShain_To > @varTargetDatePA_To
        SET @varTargetGetsudo_To = LEFT(CONVERT(varchar(10),DateAdd(month, +1, @varTargetDateShain_To),111), 7)
    ELSE
        SET @varTargetGetsudo_To = LEFT(CONVERT(varchar(10),DateAdd(month, +1, @varTargetDatePA_To),111), 7)
    
    -- 事前削除
    DELETE FROM [W_DL_M_月度別社員履歴]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- W_DL_M_月度別社員履歴へ登録
    INSERT INTO [W_DL_M_月度別社員履歴]
    (
         [作成日時]
        ,[AspitID]
        ,[締年月度]
        ,[企業CD]
        ,[社員CD]
        ,[店舗CD]
        ,[部署CD]
    )
    SELECT
         @varCreateDate AS 作成日時
        ,@varAspitID AS AspitID
        ,[締年月度]
        ,[企業CD]
        ,[社員CD]
        ,[店舗CD]
        ,[部署CD]
    FROM [M_月度別社員履歴] WITH(NOLOCK)
    WHERE EXISTS (
        SELECT * FROM W_DL_B_勤怠実績F WITH(NOLOCK) 
        WHERE W_DL_B_勤怠実績F.[作成日時] = @varCreateDate
        AND W_DL_B_勤怠実績F.[AspitID] = @varAspitID
        AND W_DL_B_勤怠実績F.企業CD = [M_月度別社員履歴].企業CD
        AND W_DL_B_勤怠実績F.社員CD = [M_月度別社員履歴].社員CD
    )
    AND [締年月度] BETWEEN @varTargetGetsudo_From AND @varTargetGetsudo_To
    
    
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
