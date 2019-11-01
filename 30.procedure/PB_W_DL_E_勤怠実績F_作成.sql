if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_E_勤怠実績F_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_E_勤怠実績F_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_E_勤怠実績F_作成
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
 *  オブジェクト: [PB_W_DL_E_勤怠実績F_作成]
 *  機能概要    : E_勤怠FのデータをW_DL_E_勤怠実績Fへ登録（※当面はE_勤怠Fを参照）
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
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 ************************************************************************/
    DECLARE @sqlQuery               NVARCHAR(MAX)   -- SQL文
    DECLARE @sqlParmDef             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @varEmployeeNameLike    NVARCHAR(22)    -- 氏名(LIKE検索用)
    
    -- 事前削除
    DELETE FROM [W_DL_E_勤怠実績F]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- SQL構築（W_DL_E_勤怠実績Fへ登録）
    SET @sqlQuery = ''
    SET @sqlQuery = @sqlQuery + 'INSERT INTO [W_DL_E_勤怠実績F] '
    SET @sqlQuery = @sqlQuery + '('
    SET @sqlQuery = @sqlQuery + '     [作成日時]'
    SET @sqlQuery = @sqlQuery + '    ,[AspitID]'
    SET @sqlQuery = @sqlQuery + '    ,[企業CD]'
    SET @sqlQuery = @sqlQuery + '    ,[社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,[年月日]'
    SET @sqlQuery = @sqlQuery + '    ,[店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,[部署CD]'
    SET @sqlQuery = @sqlQuery + '    ,[勤務区分]'
    SET @sqlQuery = @sqlQuery + '    ,[出勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,[退勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩1開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩1終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩2開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩2終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩3開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩3終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[実労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,[全休憩時間]'
    SET @sqlQuery = @sqlQuery + '    ,[残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[ｼﾌﾄﾊﾟﾀｰﾝCD]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾕｰｻﾞID]'
    SET @sqlQuery = @sqlQuery + '    ,[更新日付]'
    SET @sqlQuery = @sqlQuery + ') '
    SET @sqlQuery = @sqlQuery + 'SELECT'
    SET @sqlQuery = @sqlQuery + '     @varCreateDate AS 作成日時'
    SET @sqlQuery = @sqlQuery + '    ,@varAspitID AS AspitID'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[企業CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[年月日]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[部署CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[勤務区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[出勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[退勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩1開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩1終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩2開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩2終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩3開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩3終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[実労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[全休憩時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｼﾌﾄﾊﾟﾀｰﾝCD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾕｰｻﾞID]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[更新日付]'
    SET @sqlQuery = @sqlQuery + ' FROM [E_勤怠F] AS 勤怠実績 WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' INNER JOIN [M_社員] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + '    ON [M_社員].[企業CD] = 勤怠実績.[企業CD]'
    SET @sqlQuery = @sqlQuery + '   AND [M_社員].[社員CD] = 勤怠実績.[社員CD]'
    -- ・従業員コード
    SET @sqlQuery = @sqlQuery + ' WHERE [M_社員].[表示用社員CD] BETWEEN @numEmployeeCode_From AND @numEmployeeCode_To'
    -- ・対象店舗の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND EXISTS '
    SET @sqlQuery = @sqlQuery + '(SELECT * FROM [W_抽出条件_選択店舗] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' WHERE [W_抽出条件_選択店舗].[作成日時] = @varCreateDate'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[AspitID] = @varAspitID'
    If @intDisplayTenpoKubun = 1
    BEGIN
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[選択企業CD] = [M_社員].[企業CD]'
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[選択店舗CD] = [M_社員].[店舗CD]'
    END
    ELSE
    BEGIN
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[選択企業CD] = 勤怠実績.[企業CD]'
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[選択店舗CD] = 勤怠実績.[店舗CD]'
    END
    SET @sqlQuery = @sqlQuery + ')'
    -- ・対象部署の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND EXISTS '
    SET @sqlQuery = @sqlQuery + '(SELECT * FROM [W_抽出条件_選択部署] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' WHERE [W_抽出条件_選択部署].[作成日時] = @varCreateDate'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[AspitID] = @varAspitID'
    If @intDisplayTenpoKubun = 1
    BEGIN
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[選択企業CD] = [M_社員].[企業CD]'
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[選択部署CD] = [M_社員].[部署CD]'
    END
    ELSE
    BEGIN
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[選択企業CD] = 勤怠実績.[企業CD]'
        SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[選択部署CD] = 勤怠実績.[部署CD]'
    END
    SET @sqlQuery = @sqlQuery + ')'
    -- ・対象期間の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND 勤怠実績.[年月日] >= (CASE WHEN [M_社員].[社員区分] = 0 THEN @varTargetDateShain_From ELSE @varTargetDatePA_From END)'
    SET @sqlQuery = @sqlQuery + ' AND 勤怠実績.[年月日] <= (CASE WHEN [M_社員].[社員区分] = 0 THEN @varTargetDateShain_To ELSE @varTargetDatePA_To END)'
    -- ・各種従業員区分の絞り込み
    If @bitEmploeeKubun_Shain = 1
    BEGIN
        If @bitEmploeeKubun_PartTime = 1
        BEGIN
            If @bitEmploeeKubun_Arbeit <> 1
                SET @sqlQuery = @sqlQuery + ' AND [M_社員].[社員区分] IN (0, 1)'
        END
        ELSE
        BEGIN
            If @bitEmploeeKubun_Arbeit = 1
                SET @sqlQuery = @sqlQuery + ' AND [M_社員].[社員区分] IN (0, 2)'
            ELSE
                SET @sqlQuery = @sqlQuery + ' AND [M_社員].[社員区分] = 0'
        END
    END
    ELSE
    BEGIN
        If @bitEmploeeKubun_PartTime = 1
        BEGIN
            If @bitEmploeeKubun_Arbeit = 1
                SET @sqlQuery = @sqlQuery + ' AND [M_社員].[社員区分] IN (1, 2)'
            ELSE
                SET @sqlQuery = @sqlQuery + ' AND [M_社員].[社員区分] = 1'
        END
        ELSE
        BEGIN
            If @bitEmploeeKubun_Arbeit = 1
                SET @sqlQuery = @sqlQuery + ' AND [M_社員].[社員区分] = 2'
        END
    END
    -- ・退職者表示可否
    If @bitRetireeDisplay <> 1
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[退社年月日] >= (CASE WHEN [M_社員].[社員区分] = 0 THEN @varTargetDateShain_From ELSE @varTargetDatePA_From END)'
    -- ・氏名
    SET @varEmployeeNameLike = @varEmployeeName
    If @intEmployeeName_Method = 2 --2:完全一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] = @varEmployeeName'
    END
    ELSE IF @intEmployeeName_Method = 1 --1:部分一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] LIKE @varEmployeeNameLike'
        SET @varEmployeeNameLike = '%' + @varEmployeeName + '%'
    END
    ELSE IF @intEmployeeName_Method = 3 --3:前方一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] LIKE @varEmployeeNameLike'
        SET @varEmployeeNameLike = @varEmployeeName + '%'
    END
    ELSE IF @intEmployeeName_Method = 4 --4:後方一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] LIKE @varEmployeeNameLike'
        SET @varEmployeeNameLike = '%' + @varEmployeeName
    END
    -- ・管理区分
    If @numKanriKubunKigyoCode_1 > 0
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[企業CD] = @numKanriKubunKigyoCode_1'
        SET @sqlQuery = @sqlQuery + ' AND ([M_社員].[管理区分] = @numKanriKubunCode_1 OR [M_社員].[管理区分2] = @numKanriKubunCode_1 OR [M_社員].[管理区分3] = @numKanriKubunCode_1)'
    END
    If @numKanriKubunKigyoCode_2 > 0
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[企業CD] = @numKanriKubunKigyoCode_2'
        SET @sqlQuery = @sqlQuery + ' AND ([M_社員].[管理区分] = @numKanriKubunCode_2 OR [M_社員].[管理区分2] = @numKanriKubunCode_2 OR [M_社員].[管理区分3] = @numKanriKubunCode_2)'
    END
    If @numKanriKubunKigyoCode_3 > 0
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[企業CD] = @numKanriKubunKigyoCode_3'
        SET @sqlQuery = @sqlQuery + ' AND ([M_社員].[管理区分] = @numKanriKubunCode_3 OR [M_社員].[管理区分2] = @numKanriKubunCode_3 OR [M_社員].[管理区分3] = @numKanriKubunCode_3)'
    END
    
    -- SQLパラメータ定義
    SET @sqlParmDef = N'@varCreateDate varchar(26)'
    SET @sqlParmDef = @sqlParmDef + N', @varAspitID nvarchar(60)'
    SET @sqlParmDef = @sqlParmDef + N', @numEmployeeCode_From numeric(9, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @numEmployeeCode_To numeric(9, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @varTargetDateShain_From varchar(10)'
    SET @sqlParmDef = @sqlParmDef + N', @varTargetDateShain_To varchar(10)'
    SET @sqlParmDef = @sqlParmDef + N', @varTargetDatePA_From varchar(10)'
    SET @sqlParmDef = @sqlParmDef + N', @varTargetDatePA_To varchar(10)'
    SET @sqlParmDef = @sqlParmDef + N', @varEmployeeName nvarchar(20)'
    SET @sqlParmDef = @sqlParmDef + N', @varEmployeeNameLike nvarchar(22)'
    SET @sqlParmDef = @sqlParmDef + N', @numKanriKubunKigyoCode_1 numeric(8, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @numKanriKubunKigyoCode_2 numeric(8, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @numKanriKubunKigyoCode_3 numeric(8, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @numKanriKubunCode_1 numeric(2, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @numKanriKubunCode_2 numeric(2, 0)'
    SET @sqlParmDef = @sqlParmDef + N', @numKanriKubunCode_3 numeric(2, 0)'
    
    --SELECT @sqlQuery,
    --    @sqlParmDef,
    --    @varCreateDate,
    --    @varAspitID,
    --    @numEmployeeCode_From,
    --    @numEmployeeCode_To,
    --    @varTargetDateShain_From,
    --    @varTargetDateShain_To,
    --    @varTargetDatePA_From,
    --    @varTargetDatePA_To,
    --    @varEmployeeName,
    --    @varEmployeeNameLike,
    --    @numKanriKubunKigyoCode_1,
    --    @numKanriKubunKigyoCode_2,
    --    @numKanriKubunKigyoCode_3,
    --    @numKanriKubunCode_1,
    --    @numKanriKubunCode_2,
    --    @numKanriKubunCode_3
    
    -- SQL呼び出し
    EXEC sp_executesql @sqlQuery,
        @sqlParmDef,
        @varCreateDate,
        @varAspitID,
        @numEmployeeCode_From,
        @numEmployeeCode_To,
        @varTargetDateShain_From,
        @varTargetDateShain_To,
        @varTargetDatePA_From,
        @varTargetDatePA_To,
        @varEmployeeName,
        @varEmployeeNameLike,
        @numKanriKubunKigyoCode_1,
        @numKanriKubunKigyoCode_2,
        @numKanriKubunKigyoCode_3,
        @numKanriKubunCode_1,
        @numKanriKubunCode_2,
        @numKanriKubunCode_3
    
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
