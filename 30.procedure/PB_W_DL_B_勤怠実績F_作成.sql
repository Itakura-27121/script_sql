if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_B_勤怠実績F_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_B_勤怠実績F_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_B_勤怠実績F_作成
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
 *  オブジェクト: [PB_W_DL_B_勤怠実績F_作成]
 *  機能概要    : B_勤怠実績FのデータをW_DL_B_勤怠実績Fへ登録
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
 *              : Rev 19.2.7   No.17_088 勤怠大改修PJ_2次（s-682） タイムアウトエラー対応によりパラメーター化クエリ廃止 by tamura
 ************************************************************************/
    DECLARE @sqlQuery               NVARCHAR(MAX)   -- SQL文
    DECLARE @sqlParmDef             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @varEmployeeNameLike    NVARCHAR(22)    -- 氏名(LIKE検索用)
    
    -- 事前削除
    DELETE FROM [W_DL_B_勤怠実績F]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- SQL構築（W_DL_B_勤怠実績Fへ登録）
    SET @sqlQuery = ''
    SET @sqlQuery = @sqlQuery + 'INSERT INTO [W_DL_B_勤怠実績F] '
    SET @sqlQuery = @sqlQuery + '('
    SET @sqlQuery = @sqlQuery + '     [作成日時]'
    SET @sqlQuery = @sqlQuery + '    ,[AspitID]'
    SET @sqlQuery = @sqlQuery + '    ,[企業CD]'
    SET @sqlQuery = @sqlQuery + '    ,[年月日]'
    SET @sqlQuery = @sqlQuery + '    ,[社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,[適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,[店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,[部署CD]'
    SET @sqlQuery = @sqlQuery + '    ,[勤務区分]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻出勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻退勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻休憩1開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻休憩1終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻休憩2開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻休憩2終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻休憩3開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻休憩3終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[出勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,[退勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩1開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩1終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩2開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩2終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩3開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩3終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,[実労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価1時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価2時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価3時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価4時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩1時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩2時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩3時間]'
    SET @sqlQuery = @sqlQuery + '    ,[残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価1残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価2残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価3残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価4残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[普通残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[深夜時間]'
    SET @sqlQuery = @sqlQuery + '    ,[深夜残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休出残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[早出時間]'
    SET @sqlQuery = @sqlQuery + '    ,[遅刻早退時間]'
    SET @sqlQuery = @sqlQuery + '    ,[所定内残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[人件費]'
    SET @sqlQuery = @sqlQuery + '    ,[残業人件費]'
    SET @sqlQuery = @sqlQuery + '    ,[深夜人件費]'
    SET @sqlQuery = @sqlQuery + '    ,[調整金額1]'
    SET @sqlQuery = @sqlQuery + '    ,[調整金額2]'
    SET @sqlQuery = @sqlQuery + '    ,[調整金額3]'
    SET @sqlQuery = @sqlQuery + '    ,[交通費]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ1]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ2]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ3]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ4]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ5]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額1]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額2]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額3]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額4]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額5]'
    SET @sqlQuery = @sqlQuery + '    ,[入力店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,[応援ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[修正ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[その他変更ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[打刻なしﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[確認ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[交通費変更ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[再計算対象ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,[表示用社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,[社員区分]'
    SET @sqlQuery = @sqlQuery + '    ,[氏名]'
    SET @sqlQuery = @sqlQuery + '    ,[基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯1単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯2単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯3単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯4単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯1残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯2残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯3残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯4残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯1深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯2深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯3深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,[時間帯4深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,[残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,[休出単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ1単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ2単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ3単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ4単価]'
    SET @sqlQuery = @sqlQuery + '    ,[備考]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾕｰｻﾞID]'
    SET @sqlQuery = @sqlQuery + '    ,[更新日付]'
    SET @sqlQuery = @sqlQuery + ')'
    SET @sqlQuery = @sqlQuery + 'SELECT'
    SET @sqlQuery = @sqlQuery + '     ''' + @varCreateDate + ''' AS 作成日時'
    SET @sqlQuery = @sqlQuery + '    ,''' + @varAspitID + ''' AS AspitID'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[企業CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[年月日]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[部署CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[勤務区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻出勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻退勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻休憩1開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻休憩1終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻休憩2開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻休憩2終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻休憩3開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻休憩3終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[出勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[退勤時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩1開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩1終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩2開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩2終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩3開始時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩3終了時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[実労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価1時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価2時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価3時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価4時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩1時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩2時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休憩3時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価1残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価2残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価3残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[単価4残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[普通残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[深夜時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[深夜残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休出残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[早出時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[遅刻早退時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[所定内残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[人件費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[残業人件費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[深夜人件費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[調整金額1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[調整金額2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[調整金額3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[交通費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ5]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ金額1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ金額2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ金額3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ金額4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ｶｳﾝﾄ金額5]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[入力店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[応援ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[修正ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[その他変更ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[打刻なしﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[確認ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[交通費変更ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[再計算対象ﾌﾗｸﾞ]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[表示用社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[社員区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[氏名]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯1単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯2単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯3単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯4単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯1残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯2残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯3残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯4残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯1深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯2深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯3深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[時間帯4深夜単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[残業単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[休出単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾏｽﾀ単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾏｽﾀ1単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾏｽﾀ2単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾏｽﾀ3単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾏｽﾀ4単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[備考]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[ﾕｰｻﾞID]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠実績.[更新日付]'
    SET @sqlQuery = @sqlQuery + ' FROM [B_勤怠実績F] AS 勤怠実績 WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' INNER JOIN [M_社員] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + '    ON [M_社員].[企業CD] = 勤怠実績.[企業CD]'
    SET @sqlQuery = @sqlQuery + '   AND [M_社員].[社員CD] = 勤怠実績.[社員CD]'
    -- ・従業員コード
    SET @sqlQuery = @sqlQuery + ' WHERE [M_社員].[表示用社員CD] BETWEEN ' + convert(varchar,@numEmployeeCode_From) + ' and ' + convert(varchar,@numEmployeeCode_To)
    -- ・対象店舗の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND EXISTS '
    SET @sqlQuery = @sqlQuery + '(SELECT * FROM [W_抽出条件_選択店舗] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' WHERE [W_抽出条件_選択店舗].[作成日時] = ''' + @varCreateDate + ''''
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[AspitID] = ''' + @varAspitID + ''''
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
    SET @sqlQuery = @sqlQuery + ' WHERE [W_抽出条件_選択部署].[作成日時] = ''' + @varCreateDate + ''''
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[AspitID] = ''' + @varAspitID + ''''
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
    SET @sqlQuery = @sqlQuery + ' AND 勤怠実績.[年月日] >= (CASE WHEN [M_社員].[社員区分] = 0 THEN ''' + @varTargetDateShain_From + ''' ELSE ''' + @varTargetDatePA_From + ''' END)'
    SET @sqlQuery = @sqlQuery + ' AND 勤怠実績.[年月日] <= (CASE WHEN [M_社員].[社員区分] = 0 THEN ''' + @varTargetDateShain_To + ''' ELSE ''' + @varTargetDatePA_To + ''' END)'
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
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[退社年月日] >= (CASE WHEN [M_社員].[社員区分] = 0 THEN ''' + @varTargetDateShain_From + ''' ELSE ''' + @varTargetDatePA_From + ''' END)'
    -- ・氏名
    SET @varEmployeeNameLike = @varEmployeeName
    If @intEmployeeName_Method = 2 --2:完全一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] = ''' + @varEmployeeName + ''''
    END
    ELSE IF @intEmployeeName_Method = 1 --1:部分一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] LIKE ''%' + @varEmployeeName + '%'''
    END
    ELSE IF @intEmployeeName_Method = 3 --3:前方一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] LIKE ''' + @varEmployeeName + '%'''
    END
    ELSE IF @intEmployeeName_Method = 4 --4:後方一致
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[氏名] LIKE ''%' + @varEmployeeName + ''''
    END
    -- ・管理区分
    If @numKanriKubunKigyoCode_1 > 0
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[企業CD] = ' + convert(varchar,@numKanriKubunKigyoCode_1)
        SET @sqlQuery = @sqlQuery + ' AND ([M_社員].[管理区分] = ' + convert(varchar,@numKanriKubunCode_1) + ' OR [M_社員].[管理区分2] = ' + convert(varchar,@numKanriKubunCode_1) + ' OR [M_社員].[管理区分3] = ' + convert(varchar,@numKanriKubunCode_1) + ')'
    END
    If @numKanriKubunKigyoCode_2 > 0
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[企業CD] = ' + convert(varchar,@numKanriKubunKigyoCode_2)
        SET @sqlQuery = @sqlQuery + ' AND ([M_社員].[管理区分] = ' + convert(varchar,@numKanriKubunCode_2) + ' OR [M_社員].[管理区分2] = ' + convert(varchar,@numKanriKubunCode_2) + ' OR [M_社員].[管理区分3] = ' + convert(varchar,@numKanriKubunCode_2) + ')'
    END
    If @numKanriKubunKigyoCode_3 > 0
    BEGIN
        SET @sqlQuery = @sqlQuery + ' AND [M_社員].[企業CD] = ' + convert(varchar,@numKanriKubunKigyoCode_3)
        SET @sqlQuery = @sqlQuery + ' AND ([M_社員].[管理区分] = ' + convert(varchar,@numKanriKubunCode_3) + ' OR [M_社員].[管理区分2] = ' + convert(varchar,@numKanriKubunCode_3) + ' OR [M_社員].[管理区分3] = ' + convert(varchar,@numKanriKubunCode_3) + ')'
    END
    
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
    EXEC sp_executesql @sqlQuery
    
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
