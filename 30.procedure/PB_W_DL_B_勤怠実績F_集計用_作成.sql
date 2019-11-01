if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_B_勤怠実績F_集計用_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_B_勤怠実績F_集計用_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_B_勤怠実績F_集計用_作成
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
 *  オブジェクト: [PB_W_DL_B_勤怠実績F_集計用_作成]
 *  機能概要    : 勤怠集計は月度検索なので、月度を年月日に修正し[PB_W_DL_B_勤怠実績F_作成]に渡す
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
 *  備考        : TBP211.exeから[W_抽出条件_選択店舗],[W_抽出条件_選択部署]の作成後に呼び出される前提
 *  更新履歴    : Rev 19.10.17 No.19_030 勤怠データダウンロードレスポンス対応の件(s-1000) by 力久
 *              :              画面から月度の選択を行った場合、日部分は、'01'で渡ってくる前提で、FCも考慮し、FROM-TO前後1カ月分のデータをワークに入れるようにする by tamura
 ************************************************************************/
    DECLARE @varConvertTargetDateShain_From VARCHAR(10) --月度→日付変換後 対象期間(社員)From
    DECLARE @varConvertTargetDateShain_To   VARCHAR(10) --月度→日付変換後 対象期間(社員)To
    DECLARE @varConvertTargetDatePA_From    VARCHAR(10) --月度→日付変換後 対象期間(PA)From
    DECLARE @varConvertTargetDatePA_To      VARCHAR(10) --月度→日付変換後 対象期間(PA)To
    
     SELECT
         @varConvertTargetDateShain_From = CONVERT(varchar,DATEADD(MONTH,-1,@varTargetDateShain_From),111)
       , @varConvertTargetDateShain_To   = CONVERT(varchar,DATEADD(DAY,-1,DATEADD(MONTH,2,@varTargetDateShain_To)),111)
       , @varConvertTargetDatePA_From    = CONVERT(varchar,DATEADD(MONTH,-1,@varTargetDatePA_From),111)
       , @varConvertTargetDatePA_To      = CONVERT(varchar,DATEADD(DAY,-1,DATEADD(MONTH,2,@varTargetDatePA_To)),111)
    
    EXEC [dbo].[PB_W_DL_B_勤怠実績F_作成] @varCreateDate, @varAspitID, @varConvertTargetDateShain_From, @varConvertTargetDateShain_To, @varConvertTargetDatePA_From, @varConvertTargetDatePA_To, @intDisplayTenpoKubun, @bitEmploeeKubun_Shain, @bitEmploeeKubun_PartTime, @bitEmploeeKubun_Arbeit, @bitRetireeDisplay, @numEmployeeCode_From, @numEmployeeCode_To, @varEmployeeName, @intEmployeeName_Method, @numKanriKubunKigyoCode_1, @numKanriKubunCode_1, @numKanriKubunKigyoCode_2, @numKanriKubunCode_2, @numKanriKubunKigyoCode_3, @numKanriKubunCode_3
    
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
