if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_B_勤怠実績締集計F_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PB_W_DL_B_勤怠実績締集計F_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PB_W_DL_B_勤怠実績締集計F_作成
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
 *  オブジェクト: [PB_W_DL_B_勤怠実績締集計F_作成]
 *  機能概要    : B_勤怠実績締集計FのデータをW_DL_B_勤怠実績締集計Fへ登録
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
 *              : Rev 19.3.22  No.17_089 勤怠大改修PJ_3次（s-682） [店舗CD]を追加 by 吉村
 *              : Rev 19.10.17 No.19_030 勤怠データダウンロードレスポンス対応の件(s-1000) by 力久
 *              : Rev 20.05.18 No.149 勤怠データダウンロードのタイムアウトエラー対応(help-5549) by 吉村み
 *              : Rev 20.06.30 No.169 勤怠データダウンロードのタイムアウトエラー対応(help-5549) by 吉村み
 *              : Rev 20.11.10 No.108 勤怠データダウンロードのパターン項目追加（s-1035） by 松尾
 ************************************************************************/
    DECLARE @sqlQuery               NVARCHAR(MAX)   -- SQL文
	DECLARE @sqlQueryLogInsert      NVARCHAR(MAX)   -- SQL文(ログ登録用)
	DECLARE @sqlQueryLogDelete      NVARCHAR(MAX)   -- SQL文(ログ削除用)
    DECLARE @sqlParmDef             NVARCHAR(MAX)   -- SQLパラメータ定義
	DECLARE @sqlParmDefLogInsert    NVARCHAR(MAX)   -- SQLパラメータ定義(ログ登録用)
	DECLARE @sqlParmDefLogDelete    NVARCHAR(MAX)   -- SQLパラメータ定義(ログ削除用)
    DECLARE @varEmployeeNameLike    NVARCHAR(22)    -- 氏名(LIKE検索用)
	DECLARE @varProcedureName		VARCHAR(1000)   -- プロシージャ名(補足情報用)
    SET @varProcedureName = 'PB_W_DL_B_勤怠実績締集計F_作成'

	--**************************************************************
	--調査用のログ登録用
    -- SQL構築（L_エラーＳＱＬ情報Fへ登録）
    SET @sqlQueryLogInsert = ''
    SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' INSERT INTO [L_エラーＳＱＬ情報F]('
    SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' [発生日時]'
    SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' , [処理SQL]'
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' , [補足情報]'
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' )'
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' VALUES('
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' @varCreateDate'
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' , @sqlQuery'
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' , @varProcedureName'
	SET @sqlQueryLogInsert = @sqlQueryLogInsert + ' )'

    -- SQLパラメータ定義
    SET @sqlParmDefLogInsert = N'@varCreateDate varchar(19)'
    SET @sqlParmDefLogInsert = @sqlParmDefLogInsert + N', @sqlQuery varchar(8000)'
	SET @sqlParmDefLogInsert = @sqlParmDefLogInsert + N', @varProcedureName varchar(1000)'

    --SELECT @sqlQueryLogInsert,
    --    @sqlParmDefLogInsert
    --    @varCreateDate,
	--    @sqlQuery,
    --    @varProcedureName
	--**************************************************************

	--**************************************************************
	--調査用のログ削除用
	-- SQL構築（L_エラーＳＱＬ情報Fを削除）
	SET @sqlQueryLogDelete = ''
	SET @sqlQueryLogDelete = @sqlQueryLogDelete + ' DELETE FROM [L_エラーＳＱＬ情報F]'
	SET @sqlQueryLogDelete = @sqlQueryLogDelete + ' WHERE [発生日時] = @varCreateDate'
	SET @sqlQueryLogDelete = @sqlQueryLogDelete + ' AND [補足情報] = @varProcedureName'

	-- SQLパラメータ定義
	SET @sqlParmDefLogDelete = N'@varCreateDate varchar(19)'
	SET @sqlParmDefLogDelete = @sqlParmDefLogDelete + N', @varProcedureName varchar(1000)'

	--SELECT @sqlQueryLogDelete,
	--    @sqlParmDefLogDelete,
	--    @varCreateDate,
	--    @varProcedureName
	--**************************************************************


    -- 事前削除
    DELETE FROM [W_DL_B_勤怠実績締集計F]
     WHERE [作成日時] = @varCreateDate
       AND [AspitID] = @varAspitID
    
    -- SQL構築（W_DL_B_勤怠実績締集計Fへ登録）
    SET @sqlQuery = ''
    SET @sqlQuery = @sqlQuery + 'INSERT INTO [W_DL_B_勤怠実績締集計F] '
    SET @sqlQuery = @sqlQuery + '('
    SET @sqlQuery = @sqlQuery + '     [作成日時]'
    SET @sqlQuery = @sqlQuery + '    ,[AspitID]'
    SET @sqlQuery = @sqlQuery + '    ,[企業CD]'
    SET @sqlQuery = @sqlQuery + '    ,[適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,[年月]'
    SET @sqlQuery = @sqlQuery + '    ,[社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,[表示用社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,[社員区分]'
    SET @sqlQuery = @sqlQuery + '    ,[氏名]'
    SET @sqlQuery = @sqlQuery + '    ,[店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,[区分0件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分1件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分2件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分3件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分4件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分5件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分6件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分7件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分8件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分9件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分10件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分11件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分12件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分13件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分14件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分15件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分16件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分17件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分18件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分19件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分20件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分21件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分22件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分23件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分24件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分25件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分26件数]'
    SET @sqlQuery = @sqlQuery + '    ,[区分0時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分1時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分2時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分3時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分4時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分5時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分6時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分7時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分8時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分9時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分10時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分11時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分12時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分13時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分14時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分15時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分16時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分17時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分18時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分19時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分20時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分21時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分22時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分23時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分24時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分25時間]'
    SET @sqlQuery = @sqlQuery + '    ,[区分26時間]'
    SET @sqlQuery = @sqlQuery + '    ,[実労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価1時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価2時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価3時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価4時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価1金額]'
    SET @sqlQuery = @sqlQuery + '    ,[単価2金額]'
    SET @sqlQuery = @sqlQuery + '    ,[単価3金額]'
    SET @sqlQuery = @sqlQuery + '    ,[単価4金額]'
    SET @sqlQuery = @sqlQuery + '    ,[残業金額]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩1時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩2時間]'
    SET @sqlQuery = @sqlQuery + '    ,[休憩3時間]'
    SET @sqlQuery = @sqlQuery + '    ,[残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[普通残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価1残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価2残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価3残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[単価4残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[深夜時間]'
    SET @sqlQuery = @sqlQuery + '    ,[深夜残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[早出時間]'
    SET @sqlQuery = @sqlQuery + '    ,[遅刻早退時間]'
    SET @sqlQuery = @sqlQuery + '    ,[算出労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,[算出残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[出勤日数]'
    SET @sqlQuery = @sqlQuery + '    ,[有休日数]'
    SET @sqlQuery = @sqlQuery + '    ,[欠勤日数]'
    SET @sqlQuery = @sqlQuery + '    ,[人件費]'
    SET @sqlQuery = @sqlQuery + '    ,[人件費累計]'
    SET @sqlQuery = @sqlQuery + '    ,[調整金額1]'
    SET @sqlQuery = @sqlQuery + '    ,[調整金額2]'
    SET @sqlQuery = @sqlQuery + '    ,[調整金額3]'
    SET @sqlQuery = @sqlQuery + '    ,[基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,[単価1]'
    SET @sqlQuery = @sqlQuery + '    ,[単価2]'
    SET @sqlQuery = @sqlQuery + '    ,[単価3]'
    SET @sqlQuery = @sqlQuery + '    ,[単価4]'
    SET @sqlQuery = @sqlQuery + '    ,[新単価開始日]'
    SET @sqlQuery = @sqlQuery + '    ,[新基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,[新単価1]'
    SET @sqlQuery = @sqlQuery + '    ,[新単価2]'
    SET @sqlQuery = @sqlQuery + '    ,[新単価3]'
    SET @sqlQuery = @sqlQuery + '    ,[新単価4]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ日給]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ単価UP適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ単価1]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ単価2]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ単価3]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ単価4]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新日給]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新単価UP適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新単価1]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新単価2]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新単価3]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾏｽﾀ新単価4]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ1]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ2]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ3]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ4]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ5]'
    SET @sqlQuery = @sqlQuery + '    ,[交通費]'
    SET @sqlQuery = @sqlQuery + '    ,[応援元交通費]'
    SET @sqlQuery = @sqlQuery + '    ,[応援先交通費]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額1]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額2]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額3]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額4]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額5]'
    SET @sqlQuery = @sqlQuery + '    ,[年変形月労働時間_勤怠]'
    SET @sqlQuery = @sqlQuery + '    ,[年変形月労働時間_労基限度]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ1応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ2応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ3応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ4応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ5応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額1応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額2応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額3応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額4応援]'
    SET @sqlQuery = @sqlQuery + '    ,[ｶｳﾝﾄ金額5応援]'
    SET @sqlQuery = @sqlQuery + '    ,[時間外区分]'
    SET @sqlQuery = @sqlQuery + '    ,[定額残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,[変形労働種別]'
    SET @sqlQuery = @sqlQuery + '    ,[月所定時間]'
    SET @sqlQuery = @sqlQuery + '    ,[月度内研修者区分]'
    SET @sqlQuery = @sqlQuery + '    ,[研修時間]'
    SET @sqlQuery = @sqlQuery + '    ,[研修後労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,[ﾕｰｻﾞID]'
    SET @sqlQuery = @sqlQuery + '    ,[更新日付]'
    SET @sqlQuery = @sqlQuery + ') '
    SET @sqlQuery = @sqlQuery + 'SELECT'
    SET @sqlQuery = @sqlQuery + '     @varCreateDate AS 作成日時'
    SET @sqlQuery = @sqlQuery + '    ,@varAspitID AS AspitID'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[企業CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[年月]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[表示用社員CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[社員区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[氏名]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[店舗CD]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分0件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分1件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分2件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分3件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分4件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分5件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分6件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分7件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分8件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分9件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分10件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分11件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分12件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分13件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分14件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分15件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分16件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分17件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分18件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分19件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分20件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分21件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分22件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分23件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分24件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分25件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分26件数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分0時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分1時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分2時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分3時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分4時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分5時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分6時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分7時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分8時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分9時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分10時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分11時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分12時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分13時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分14時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分15時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分16時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分17時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分18時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分19時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分20時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分21時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分22時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分23時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分24時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分25時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[区分26時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[実労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価1時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価2時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価3時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価4時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価1金額]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価2金額]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価3金額]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価4金額]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[残業金額]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[休憩1時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[休憩2時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[休憩3時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[普通残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価1残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価2残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価3残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価4残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[深夜時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[深夜残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[早出時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[遅刻早退時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[算出労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[算出残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[出勤日数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[有休日数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[欠勤日数]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[人件費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[人件費累計]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[調整金額1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[調整金額2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[調整金額3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[単価4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[新単価開始日]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[新基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[新単価1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[新単価2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[新単価3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[新単価4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ日給]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ単価UP適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ単価1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ単価2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ単価3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ単価4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新日給]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新基本単価]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新単価UP適用区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新単価1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新単価2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新単価3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾏｽﾀ新単価4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ5]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[交通費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[応援元交通費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[応援先交通費]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額1]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額2]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額3]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額4]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額5]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[年変形月労働時間_勤怠]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[年変形月労働時間_労基限度]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ1応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ2応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ3応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ4応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ5応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額1応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額2応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額3応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額4応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ｶｳﾝﾄ金額5応援]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[時間外区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[定額残業時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[変形労働種別]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[月所定時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[月度内研修者区分]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[研修時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[研修後労働時間]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[ﾕｰｻﾞID]'
    SET @sqlQuery = @sqlQuery + '    ,勤怠集計.[更新日付]'
    SET @sqlQuery = @sqlQuery + ' FROM [B_勤怠実績締集計F] AS 勤怠集計 WITH(NOLOCK,INDEX(IDX_B_勤怠実績締集計F1))'
    SET @sqlQuery = @sqlQuery + ' INNER JOIN [M_社員] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + '    ON [M_社員].[企業CD] = 勤怠集計.[企業CD]'
    SET @sqlQuery = @sqlQuery + '   AND [M_社員].[社員CD] = 勤怠集計.[社員CD]'
    -- ・従業員コード
    SET @sqlQuery = @sqlQuery + ' WHERE [M_社員].[表示用社員CD] BETWEEN @numEmployeeCode_From AND @numEmployeeCode_To'
    -- ・対象店舗の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND EXISTS '
    SET @sqlQuery = @sqlQuery + '(SELECT * FROM [W_抽出条件_選択店舗] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' WHERE [W_抽出条件_選択店舗].[作成日時] = @varCreateDate'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[AspitID] = @varAspitID'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[選択企業CD] = [M_社員].[企業CD]'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択店舗].[選択店舗CD] = [M_社員].[店舗CD]'
    SET @sqlQuery = @sqlQuery + ')'
    -- ・対象部署の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND EXISTS '
    SET @sqlQuery = @sqlQuery + '(SELECT * FROM [W_抽出条件_選択部署] WITH(NOLOCK)'
    SET @sqlQuery = @sqlQuery + ' WHERE [W_抽出条件_選択部署].[作成日時] = @varCreateDate'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[AspitID] = @varAspitID'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[選択企業CD] = [M_社員].[企業CD]'
    SET @sqlQuery = @sqlQuery + '   AND [W_抽出条件_選択部署].[選択部署CD] = [M_社員].[部署CD]'
    SET @sqlQuery = @sqlQuery + ')'
    -- ・対象期間の絞り込み
    SET @sqlQuery = @sqlQuery + ' AND ('
    SET @sqlQuery = @sqlQuery + ' ([M_社員].[社員区分] = 0 AND 勤怠集計.[年月] + ''/01'' BETWEEN @varTargetDateShain_From AND @varTargetDateShain_To)'
    SET @sqlQuery = @sqlQuery + ' OR'
    SET @sqlQuery = @sqlQuery + ' ([M_社員].[社員区分] <> 0 AND 勤怠集計.[年月] + ''/01'' BETWEEN @varTargetDatePA_From AND @varTargetDatePA_To)'
    SET @sqlQuery = @sqlQuery + ')'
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
    
	--**************************************************************
	--調査用のログ登録（L_エラーＳＱＬ情報Fへ登録）
    -- SQL呼び出し
    EXEC sp_executesql @sqlQueryLoginsert,
        @sqlParmDefLogInsert,
        @varCreateDate,
        @sqlQuery,
        @varProcedureName
	--**************************************************************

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

		--**************************************************************
		--調査用のログ削除（L_エラーＳＱＬ情報Fを削除）
		-- SQL呼び出し
		EXEC sp_executesql @sqlQueryLogDelete,
			@sqlParmDefLogDelete,
			@varCreateDate,
			@varProcedureName
		--**************************************************************

	    SET @sqlQuery = ''
	    SET @sqlQuery = @sqlQuery + 'UPDATE [W_DL_B_勤怠実績締集計F] '
	    SET @sqlQuery = @sqlQuery + ' SET '
	    SET @sqlQuery = @sqlQuery + '     [休出残業時間] = ISNULL(勤怠休出集計.残業時間, 0)'
	    SET @sqlQuery = @sqlQuery + '    ,[休出深夜時間] = ISNULL(勤怠休出集計.深夜時間, 0)'
	    SET @sqlQuery = @sqlQuery + '    ,[休出深夜残業時間] = ISNULL(勤怠休出集計.深夜残業時間, 0)'
	    SET @sqlQuery = @sqlQuery + ' FROM [W_DL_B_勤怠実績締集計F] '
	    -- 休出残業時間・休出深夜時間・休出深夜残業時間は[B_勤怠実績F]を集計して抽出
	    SET @sqlQuery = @sqlQuery + ' LEFT JOIN '
	    SET @sqlQuery = @sqlQuery + '    (SELECT'
	    SET @sqlQuery = @sqlQuery + '         勤怠休出実績.[企業CD]'
	    SET @sqlQuery = @sqlQuery + '        ,勤怠休出実績.[適用区分]'
	    SET @sqlQuery = @sqlQuery + '        ,勤怠休出実績.年月'
	    SET @sqlQuery = @sqlQuery + '        ,勤怠休出実績.[社員CD]'
	    SET @sqlQuery = @sqlQuery + '        ,SUM(勤怠休出実績.[残業時間]) AS 残業時間'
	    SET @sqlQuery = @sqlQuery + '        ,SUM(勤怠休出実績.[深夜時間]) AS 深夜時間'
	    SET @sqlQuery = @sqlQuery + '        ,SUM(勤怠休出実績.[深夜残業時間]) AS 深夜残業時間'
	    SET @sqlQuery = @sqlQuery + '     FROM'
	    SET @sqlQuery = @sqlQuery + '         (SELECT'
	    SET @sqlQuery = @sqlQuery + '              [B_勤怠実績F].[企業CD]'
	    SET @sqlQuery = @sqlQuery + '             ,[B_勤怠実績F].[年月日]'
	    SET @sqlQuery = @sqlQuery + '             ,[B_勤怠実績F].[社員CD]'
	    SET @sqlQuery = @sqlQuery + '             ,[B_勤怠実績F].[適用区分]'
	    SET @sqlQuery = @sqlQuery + '             ,[B_勤怠実績F].[残業時間]'
	    SET @sqlQuery = @sqlQuery + '             ,[B_勤怠実績F].[深夜時間]'
	    SET @sqlQuery = @sqlQuery + '             ,[B_勤怠実績F].[深夜残業時間]'
	    SET @sqlQuery = @sqlQuery + '             ,CASE WHEN [M_社員].[社員区分] = 0'
	    SET @sqlQuery = @sqlQuery + '              THEN'
	    SET @sqlQuery = @sqlQuery + '                   CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞ] = 1'
	    SET @sqlQuery = @sqlQuery + '                   THEN'
	    SET @sqlQuery = @sqlQuery + '                        CASE WHEN DATEPART(day, [B_勤怠実績F].[年月日]) <= [M_勤怠基本].[締日]'
	    SET @sqlQuery = @sqlQuery + '                        THEN LEFT([B_勤怠実績F].[年月日], 7)'
	    SET @sqlQuery = @sqlQuery + '                        ELSE LEFT(CONVERT(varchar, DATEADD(month, 1, [B_勤怠実績F].[年月日]), 111), 7)'
	    SET @sqlQuery = @sqlQuery + '                        END'
	    SET @sqlQuery = @sqlQuery + '                   ELSE'
	    SET @sqlQuery = @sqlQuery + '                        CASE WHEN DATEPART(day, [B_勤怠実績F].[年月日]) > [M_勤怠基本].[締日] OR [M_勤怠基本].[締日] = 99'
	    SET @sqlQuery = @sqlQuery + '                        THEN LEFT([B_勤怠実績F].[年月日], 7)'
	    SET @sqlQuery = @sqlQuery + '                        ELSE LEFT(CONVERT(varchar, DATEADD(month, -1, [B_勤怠実績F].[年月日]), 111), 7)'
	    SET @sqlQuery = @sqlQuery + '                        END'
	    SET @sqlQuery = @sqlQuery + '                   END'
	    SET @sqlQuery = @sqlQuery + '              ELSE'
	    SET @sqlQuery = @sqlQuery + '                   CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞPA] = 1'
	    SET @sqlQuery = @sqlQuery + '                   THEN'
	    SET @sqlQuery = @sqlQuery + '                        CASE WHEN DATEPART(day, [B_勤怠実績F].[年月日]) <= [M_勤怠基本].[締日PA]'
	    SET @sqlQuery = @sqlQuery + '                        THEN LEFT([B_勤怠実績F].[年月日], 7)'
	    SET @sqlQuery = @sqlQuery + '                        ELSE LEFT(CONVERT(varchar, DATEADD(month, 1, [B_勤怠実績F].[年月日]), 111), 7)'
	    SET @sqlQuery = @sqlQuery + '                        END'
	    SET @sqlQuery = @sqlQuery + '                   ELSE'
	    SET @sqlQuery = @sqlQuery + '                        CASE WHEN DATEPART(day, [B_勤怠実績F].[年月日]) > [M_勤怠基本].[締日PA] OR [M_勤怠基本].[締日PA] = 99'
	    SET @sqlQuery = @sqlQuery + '                        THEN LEFT([B_勤怠実績F].[年月日], 7)'
	    SET @sqlQuery = @sqlQuery + '                        ELSE LEFT(CONVERT(varchar, DATEADD(month, -1, [B_勤怠実績F].[年月日]), 111), 7)'
	    SET @sqlQuery = @sqlQuery + '                        END'
	    SET @sqlQuery = @sqlQuery + '                   END'
	    SET @sqlQuery = @sqlQuery + '              END AS 年月'
	    SET @sqlQuery = @sqlQuery + '           FROM [W_DL_B_勤怠実績F] AS B_勤怠実績F WITH(NOLOCK)'
	    SET @sqlQuery = @sqlQuery + '          INNER JOIN [M_社員] WITH(NOLOCK)'
	    SET @sqlQuery = @sqlQuery + '             ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD]'
	    SET @sqlQuery = @sqlQuery + '            AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD]'
	    SET @sqlQuery = @sqlQuery + '          INNER JOIN [M_店舗] WITH(NOLOCK)'
	    SET @sqlQuery = @sqlQuery + '             ON [M_店舗].[企業CD] = [B_勤怠実績F].[企業CD]'
	    SET @sqlQuery = @sqlQuery + '            AND [M_店舗].[店舗CD] = [B_勤怠実績F].[店舗CD]'
	    SET @sqlQuery = @sqlQuery + '           LEFT JOIN [M_企業修正]'
	    SET @sqlQuery = @sqlQuery + '             AS FC判定用企業修正 WITH(NOLOCK)'
	    SET @sqlQuery = @sqlQuery + '             ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
	    SET @sqlQuery = @sqlQuery + '            AND FC判定用企業修正.[FC店舗設定] = 1'
	    SET @sqlQuery = @sqlQuery + '           LEFT JOIN [M_勤怠基本] WITH(NOLOCK)'
	    SET @sqlQuery = @sqlQuery + '             ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠実績F].[企業CD])'
	    SET @sqlQuery = @sqlQuery + '           WHERE [B_勤怠実績F].[作成日時] = @varCreateDate '
	    SET @sqlQuery = @sqlQuery + '             AND [B_勤怠実績F].[AspitID]  = @varAspitID '
	    SET @sqlQuery = @sqlQuery + '             AND EXISTS '
	    SET @sqlQuery = @sqlQuery + '           (SELECT * FROM [VM_勤怠基本勤務区分設定2018] AS 勤務区分'
	    SET @sqlQuery = @sqlQuery + '             WHERE 勤務区分.[企業CD] = [B_勤怠実績F].[企業CD]'
	    SET @sqlQuery = @sqlQuery + '               AND 勤務区分.[店舗CD] = [B_勤怠実績F].[店舗CD]'
	    SET @sqlQuery = @sqlQuery + '               AND 勤務区分.[区分] = [B_勤怠実績F].[勤務区分]'
	    SET @sqlQuery = @sqlQuery + '               AND 勤務区分.[分類] IN (2, 3)' -- 2:休日出勤(加算有り)、3:休日出勤(加算無し)
	    SET @sqlQuery = @sqlQuery + '           )'
	    SET @sqlQuery = @sqlQuery + '         ) AS 勤怠休出実績'
	    SET @sqlQuery = @sqlQuery + '     GROUP BY'
	    SET @sqlQuery = @sqlQuery + '         勤怠休出実績.[企業CD]'
	    SET @sqlQuery = @sqlQuery + '        ,勤怠休出実績.[適用区分]'
	    SET @sqlQuery = @sqlQuery + '        ,勤怠休出実績.年月'
	    SET @sqlQuery = @sqlQuery + '        ,勤怠休出実績.[社員CD]'
	    SET @sqlQuery = @sqlQuery + '    )'
	    SET @sqlQuery = @sqlQuery + '    AS 勤怠休出集計'
	    SET @sqlQuery = @sqlQuery + '    ON 勤怠休出集計.[企業CD] = [W_DL_B_勤怠実績締集計F].[企業CD]'
	    SET @sqlQuery = @sqlQuery + '   AND 勤怠休出集計.[適用区分] = [W_DL_B_勤怠実績締集計F].[適用区分]'
	    SET @sqlQuery = @sqlQuery + '   AND 勤怠休出集計.[年月] = [W_DL_B_勤怠実績締集計F].[年月]'
	    SET @sqlQuery = @sqlQuery + '   AND 勤怠休出集計.[社員CD] = [W_DL_B_勤怠実績締集計F].[社員CD]'
	    --条件
	    SET @sqlQuery = @sqlQuery + ' WHERE  [作成日時] = @varCreateDate '
	    SET @sqlQuery = @sqlQuery + '   AND  [AspitID] = @varAspitID '
	    
	    -- SQLパラメータ定義
	    SET @sqlParmDef = N'@varCreateDate varchar(26)'
	    SET @sqlParmDef = @sqlParmDef + N', @varAspitID nvarchar(60)'
	    
	    --SELECT @sqlQuery,
	    --    @sqlParmDef,
	    --    @varCreateDate,
	    --    @varAspitID
    
		--**************************************************************
		--調査用のログ登録（L_エラーＳＱＬ情報Fへ登録）
		-- SQL呼び出し
		EXEC sp_executesql @sqlQueryLoginsert,
			@sqlParmDefLogInsert,
			@varCreateDate,
			@sqlQuery,
			@varProcedureName
		--**************************************************************

	    -- SQL呼び出し
	    EXEC sp_executesql @sqlQuery,
	        @sqlParmDef,
	        @varCreateDate,
	        @varAspitID
	     
	    IF @@error = 0
	    BEGIN

			--**************************************************************
			--調査用のログ削除（L_エラーＳＱＬ情報Fを削除）
			-- SQL呼び出し
			EXEC sp_executesql @sqlQueryLogDelete,
				@sqlParmDefLogDelete,
				@varCreateDate,
				@varProcedureName
			--**************************************************************

	        RETURN 0
	    END
	    ELSE
	    BEGIN
	        RETURN -1
	    END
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
