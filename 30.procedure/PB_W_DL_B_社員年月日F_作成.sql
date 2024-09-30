if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_B_社員年月日F_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_B_社員年月日F_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_B_社員年月日F_作成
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
 *  オブジェクト: [PB_W_DL_B_社員年月日F_作成]
 *  機能概要    : M_社員とWZ_年月日のデータをW_DL_B_社員年月日Fへ登録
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
 *              : PB_WZ_年月日_作成 実行後に呼び出される前提
 *  更新履歴    : Rev 19.10.3  No.19_030 勤怠データダウンロードレスポンス対応の件(s-1000) by tamura
 *              : Rev 24.9.24  V2A9-866 「勤怠データダウンロード.勤怠実績なし」の仕様変更（s-1267） by 川上
 ************************************************************************/
    DECLARE @sqlQuery               NVARCHAR(MAX)   -- SQL文
    DECLARE @sqlParmDef             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @varEmployeeNameLike    NVARCHAR(22)    -- 氏名(LIKE検索用)


    -- 事前削除
    DELETE FROM [W_DL_B_社員年月日F]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID

    -- SQL構築（W_DL_B_社員年月日Fへ登録）
	SET @sqlQuery = ''
	SET @sqlQuery = @sqlQuery + ' INSERT INTO W_DL_B_社員年月日F '
	SET @sqlQuery = @sqlQuery + '    SELECT '
	SET @sqlQuery = @sqlQuery + '         [WZ_年月日].[作成日時] '
	SET @sqlQuery = @sqlQuery + '        ,[WZ_年月日].[AspitID] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[企業CD] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[社員CD]  '
	SET @sqlQuery = @sqlQuery + '        ,[WZ_年月日].[年月日] '
	SET @sqlQuery = @sqlQuery + '        ,[WZ_年月日].休日区分 '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[表示用社員CD]  '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[氏名], '''') AS 氏名 '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[社員区分] AS 社員区分 '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[入社年月日], '''') AS 入社年月日 '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[退社年月日], '''') AS 退社年月日 '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[新店舗開始日], ''9999/99/99'') AS 新店舗開始日 '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[店舗CD] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[部署CD] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[新店舗CD] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[新部署CD] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[給与区分] '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].新単価開始日, ''9999/99/99'') AS 新単価開始日 '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[基本単価] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[日給] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[月給] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[新基本単価] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[新日給] '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[新月給] '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[管理区分], 0) AS 管理区分 '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2 '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3 '
	SET @sqlQuery = @sqlQuery + '        ,ISNULL([M_社員].[備考], '''') AS 社員備考 '
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[ﾕｰｻﾞID]'
	SET @sqlQuery = @sqlQuery + '        ,[M_社員].[更新日付] '
	SET @sqlQuery = @sqlQuery + '    FROM [M_社員] WITH(NOLOCK) '
	SET @sqlQuery = @sqlQuery + '   CROSS JOIN [WZ_年月日] WITH(NOLOCK) '
	SET @sqlQuery = @sqlQuery + '	  '
	SET @sqlQuery = @sqlQuery + 'WHERE '
	SET @sqlQuery = @sqlQuery + '  [WZ_年月日].[作成日時] =  @varCreateDate '
	SET @sqlQuery = @sqlQuery + '  AND [WZ_年月日].[AspitID] = @varAspitID '
    -- ・従業員コード
	SET @sqlQuery = @sqlQuery + '  AND [M_社員].[表示用社員CD] BETWEEN @numEmployeeCode_From AND @numEmployeeCode_To '
    -- ・対象店舗の絞り込み
	SET @sqlQuery = @sqlQuery + '    AND EXISTS (  '
	SET @sqlQuery = @sqlQuery + '    SELECT '
	SET @sqlQuery = @sqlQuery + '      *  '
	SET @sqlQuery = @sqlQuery + '    FROM '
	SET @sqlQuery = @sqlQuery + '      [W_抽出条件_選択店舗] WITH (NOLOCK)  '
	SET @sqlQuery = @sqlQuery + '    WHERE '
	SET @sqlQuery = @sqlQuery + '      [W_抽出条件_選択店舗].[作成日時] = @varCreateDate '
	SET @sqlQuery = @sqlQuery + '      AND [W_抽出条件_選択店舗].[AspitID] = @varAspitID '
	SET @sqlQuery = @sqlQuery + '      AND [W_抽出条件_選択店舗].[選択企業CD] = [M_社員].[企業CD]  '
	SET @sqlQuery = @sqlQuery + '      AND ( [W_抽出条件_選択店舗].[選択店舗CD] = [M_社員].[店舗CD] '
	SET @sqlQuery = @sqlQuery + '           OR [W_抽出条件_選択店舗].[選択店舗CD] = CASE WHEN [M_社員].[新店舗開始日] = ''9999/99/99'' THEN [M_社員].[店舗CD] '
	SET @sqlQuery = @sqlQuery + '               ELSE [M_社員].[新店舗CD] '
	SET @sqlQuery = @sqlQuery + '               END  )'

	
	SET @sqlQuery = @sqlQuery + '  )  '
	SET @sqlQuery = @sqlQuery + '   '
    -- ・対象部署の絞り込み
	SET @sqlQuery = @sqlQuery + '  AND EXISTS (  '
	SET @sqlQuery = @sqlQuery + '    SELECT '
	SET @sqlQuery = @sqlQuery + '      *  '
	SET @sqlQuery = @sqlQuery + '    FROM '
	SET @sqlQuery = @sqlQuery + '      [W_抽出条件_選択部署] WITH (NOLOCK)  '
	SET @sqlQuery = @sqlQuery + '    WHERE '
	SET @sqlQuery = @sqlQuery + '      [W_抽出条件_選択部署].[作成日時] = @varCreateDate '
	SET @sqlQuery = @sqlQuery + '      AND [W_抽出条件_選択部署].[AspitID] = @varAspitID '
	SET @sqlQuery = @sqlQuery + '      AND [W_抽出条件_選択部署].[選択企業CD] = [M_社員].[企業CD]  '
	SET @sqlQuery = @sqlQuery + '      AND ( [W_抽出条件_選択部署].[選択部署CD] = [M_社員].[部署CD]  '
	SET @sqlQuery = @sqlQuery + '           OR [W_抽出条件_選択部署].[選択部署CD] =  CASE WHEN [M_社員].[新店舗開始日] = ''9999/99/99'' THEN [W_抽出条件_選択部署].[選択部署CD] '
	SET @sqlQuery = @sqlQuery + '               ELSE [M_社員].[新部署CD] '
	SET @sqlQuery = @sqlQuery + '               END  )'
	
	SET @sqlQuery = @sqlQuery + '  )  '
	SET @sqlQuery = @sqlQuery + '   '

    -- ・対象期間の絞り込み
	SET @sqlQuery = @sqlQuery + '  AND [WZ_年月日].[年月日] >= (  '
	SET @sqlQuery = @sqlQuery + '    CASE  '
	SET @sqlQuery = @sqlQuery + '      WHEN [M_社員].[社員区分] = 0  '
	SET @sqlQuery = @sqlQuery + '        THEN @varTargetDateShain_From '
	SET @sqlQuery = @sqlQuery + '      ELSE @varTargetDatePA_From '
	SET @sqlQuery = @sqlQuery + '      END '
	SET @sqlQuery = @sqlQuery + '  )  '
	SET @sqlQuery = @sqlQuery + '  AND [WZ_年月日].[年月日] <= (  '
	SET @sqlQuery = @sqlQuery + '    CASE  '
	SET @sqlQuery = @sqlQuery + '      WHEN [M_社員].[社員区分] = 0  '
	SET @sqlQuery = @sqlQuery + '        THEN @varTargetDateShain_To '
	SET @sqlQuery = @sqlQuery + '      ELSE @varTargetDatePA_To '
	SET @sqlQuery = @sqlQuery + '      END '
	SET @sqlQuery = @sqlQuery + '  )  '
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
