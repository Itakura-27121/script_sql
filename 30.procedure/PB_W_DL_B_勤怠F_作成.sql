if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_B_勤怠F_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PB_W_DL_B_勤怠F_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE [dbo].[PB_W_DL_B_勤怠F_作成]
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF            Varchar(10)     -- 対象期間From   
	,@varTargetDateF_PA         Varchar(10)     -- 対象期間To
	,@varTargetDateT            Varchar(10)     -- 対象期間From(PA)
	,@varTargetDateT_PA         Varchar(10)     -- 対象期間To(PA)
	,@intDispTarget             Integer         -- 表示対象
	,@IsStaffKubunShain         Bit             -- 従業員区分_社員
	,@IsStaffKubunPartTime      Bit             -- 従業員区分_パート
	,@IsStaffKubunArbeit        Bit             -- 従業員区分_アルバイト
	,@IsOutputTaishokusha       Bit             -- 退職者区分
	,@varKanriKubun1            Varchar(10)     -- 管理区分1
	,@varKanriKubun2            Varchar(10)     -- 管理区分2
	,@varKanriKubun3            Varchar(10)     -- 管理区分3
	,@numShainCodeFrom          Decimal         -- 従業員コードFrom
	,@numShainCodeTo            Decimal         -- 従業員コードTo
	,@varShainName              Varchar(20)     -- 氏名
	,@numShainNameSearchKubun   Decimal         -- 氏名検索区分
	,@varDLFileName             Varchar(50)     -- DLファイル名
	,@numArchiveType            Decimal         -- 圧縮形式
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PB_W_DL_B_勤怠F_作成]
 *  機能概要    : B_勤怠FのデータをW_DL_B_勤怠Fへ登録
 *  引数        : @varSessionId				: SESSIONID
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF           : 対象期間From   
 *              : @varTargetDateF_PA        : 対象期間To
 *              : @varTargetDateT           : 対象期間From(PA)
 *              : @varTargetDateT_PA        : 対象期間To(PA)
 *              : @intDispTarget            : 表示対象
 *              : @IsStaffKubunShain        : 従業員区分_社員
 *              : @IsStaffKubunPartTime     : 従業員区分_パート
 *              : @IsStaffKubunArbeit       : 従業員区分_アルバイト
 *              : @IsOutputTaishokusha      : 退職者区分
 *              : @varKanriKubun1           : 管理区分1
 *              : @varKanriKubun2           : 管理区分2
 *              : @varKanriKubun3           : 管理区分3
 *              : @numShainCodeFrom         : 従業員コードFrom
 *              : @numShainCodeTo           : 従業員コードTo
 *              : @varShainName             : 氏名
 *              : @numShainNameSearchKubun  : 氏名検索区分
 *              : @varDLFileName            : DLファイル名
 *              : @numArchiveType           : 圧縮形式
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.10.24 No.16_018 アマノタイムプロ連携(#240) 新規作成 by 藤本
 ************************************************************************/

	-- 事前削除
	DELETE FROM [W_DL_B_勤怠F]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時]    = @varCreateDate
	AND [サーバー名]  = @varServerName
	
	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL文

	-- SQL構築
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + '	INSERT INTO [W_DL_B_勤怠F] ('
	SET @agstrQuery = @agstrQuery + '	  SESSIONID'
	SET @agstrQuery = @agstrQuery + '	  , [作成日時]'
	SET @agstrQuery = @agstrQuery + '	  , [サーバー名]'
	SET @agstrQuery = @agstrQuery + '	  , [企業CD]'
	SET @agstrQuery = @agstrQuery + '	  , [社員CD]'
	SET @agstrQuery = @agstrQuery + '	  , [年月日]'
	SET @agstrQuery = @agstrQuery + '	  , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '	  , [部署CD]'
	SET @agstrQuery = @agstrQuery + '	  , [勤務区分]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻出勤時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻退勤時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻休憩1開始時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻休憩1終了時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻休憩2開始時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻休憩2終了時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻休憩3開始時間]'
	SET @agstrQuery = @agstrQuery + '	  , [打刻休憩3終了時間]'
	SET @agstrQuery = @agstrQuery + '	  , [出勤時間]'
	SET @agstrQuery = @agstrQuery + '	  , [退勤時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩1開始時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩1終了時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩2開始時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩2終了時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩3開始時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩3終了時間]'
	SET @agstrQuery = @agstrQuery + '	  , [実労働時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価1時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価2時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価3時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価4時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩1時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩2時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休憩3時間]'
	SET @agstrQuery = @agstrQuery + '	  , [残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価1残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価2残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価3残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [単価4残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [普通残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [深夜時間]'
	SET @agstrQuery = @agstrQuery + '	  , [深夜残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [休出残業時間]'
	SET @agstrQuery = @agstrQuery + '	  , [早出時間]'
	SET @agstrQuery = @agstrQuery + '	  , [遅刻時間]'
	SET @agstrQuery = @agstrQuery + '	  , [早退時間]'
	SET @agstrQuery = @agstrQuery + '	  , [入力店舗CD]'
	SET @agstrQuery = @agstrQuery + '	  , [応援ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '	  , [人件費]'
	SET @agstrQuery = @agstrQuery + '	  , [ｶｳﾝﾄ1]'
	SET @agstrQuery = @agstrQuery + '	  , [ｶｳﾝﾄ2]'
	SET @agstrQuery = @agstrQuery + '	  , [ｶｳﾝﾄ3]'
	SET @agstrQuery = @agstrQuery + '	  , [備考]'
	SET @agstrQuery = @agstrQuery + '	  , [ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '	  , [更新日付]'
	SET @agstrQuery = @agstrQuery + '	)'
	SET @agstrQuery = @agstrQuery + '	SELECT'
	SET @agstrQuery = @agstrQuery + '	     ''' + @varSessionId  + ''' AS [SESSIONID]'
	SET @agstrQuery = @agstrQuery + '	    ,''' + @varCreateDate + ''' AS [作成日時]'
	SET @agstrQuery = @agstrQuery + '	    ,''' + @varServerName + ''' AS [サーバー名]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[企業CD]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[社員CD]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[年月日]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[部署CD]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[勤務区分]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻出勤時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻退勤時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻休憩1開始時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻休憩1終了時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻休憩2開始時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻休憩2終了時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻休憩3開始時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[打刻休憩3終了時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[出勤時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[退勤時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩1開始時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩1終了時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩2開始時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩2終了時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩3開始時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩3終了時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[実労働時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価1時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価2時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価3時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価4時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩1時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩2時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休憩3時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価1残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価2残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価3残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[単価4残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[普通残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[深夜時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[深夜残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[休出残業時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[早出時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[遅刻時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[早退時間]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[入力店舗CD]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[応援ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[人件費]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[ｶｳﾝﾄ1]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[ｶｳﾝﾄ2]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[ｶｳﾝﾄ3]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[備考]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '		, [B_勤怠F].[更新日付]'
	SET @agstrQuery = @agstrQuery + '	 FROM [B_勤怠F] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '	 INNER JOIN [M_社員] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '	  ON [B_勤怠F].[企業CD] = [M_社員].[企業CD]'
	SET @agstrQuery = @agstrQuery + '	 AND [B_勤怠F].[社員CD] = [M_社員].[社員CD]'


	SET @agstrQuery = @agstrQuery + '	 WHERE '
	
	-- ○対象店舗の絞り込み
	SET @agstrQuery = @agstrQuery + '    EXISTS'
	SET @agstrQuery = @agstrQuery + '	  (SELECT * FROM [WTB_給与連携DL対象店舗] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '	    WHERE [WTB_給与連携DL対象店舗].[SESSIONID]  = ''' + @varSessionId  + ''''
	SET @agstrQuery = @agstrQuery + '	      AND [WTB_給与連携DL対象店舗].[作成日時]   = ''' + @varCreateDate + ''''
	SET @agstrQuery = @agstrQuery + '	      AND [WTB_給与連携DL対象店舗].[サーバー名] = ''' + @varServerName + ''''
	--   表示対象が'現在の所属店舗'か'入力店舗'かによって紐づけるテーブルを判断分け
	If @intDispTarget = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象店舗].[選択企業CD] = [M_社員].[企業CD]'
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象店舗].[選択店舗CD] = [M_社員].[店舗CD]'
	END
	Else
	BEGIN
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象店舗].[選択企業CD] = [B_勤怠F].[企業CD]'
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象店舗].[選択店舗CD] = [B_勤怠F].[店舗CD]'
	END
	SET @agstrQuery = @agstrQuery + '	 )'
	
	-- ○対象部署の絞り込み
	SET @agstrQuery = @agstrQuery + '	 AND EXISTS'
	SET @agstrQuery = @agstrQuery + '	 (SELECT * FROM [WTB_給与連携DL対象部署] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '	    WHERE [WTB_給与連携DL対象部署].[SESSIONID]  = ''' + @varSessionId  + ''''
	SET @agstrQuery = @agstrQuery + '	      AND [WTB_給与連携DL対象部署].[作成日時]   = ''' + @varCreateDate + ''''
	SET @agstrQuery = @agstrQuery + '	      AND [WTB_給与連携DL対象部署].[サーバー名] = ''' + @varServerName + ''''
	--   表示対象が'現在の所属店舗'か'入力店舗'かによって紐づけるテーブルを判断分け
	If @intDispTarget = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象部署].[選択企業CD] = [M_社員].[企業CD]'
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象部署].[選択部署CD] = [M_社員].[部署CD]'
	END
	Else
	BEGIN
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象部署].[選択企業CD] = [B_勤怠F].[企業CD]'
		SET @agstrQuery = @agstrQuery + '	    AND [WTB_給与連携DL対象部署].[選択部署CD] = [B_勤怠F].[部署CD]'
	END
	SET @agstrQuery = @agstrQuery + '	 )'
	
	-- ○対象期間の絞り込み
	SET @agstrQuery = @agstrQuery + '    AND [B_勤怠F].年月日 >= (CASE WHEN [M_社員].[社員区分] = 0 THEN ''' + @varTargetDateF + ''' ELSE ''' + @varTargetDateF_PA + ''' END)'
	SET @agstrQuery = @agstrQuery + '    AND [B_勤怠F].年月日 <= (CASE WHEN [M_社員].[社員区分] = 0 THEN ''' + @varTargetDateT + ''' ELSE ''' + @varTargetDateT_PA + ''' END)'
	
	-- ○各種従業員区分の絞り込み
	DECLARE @agstrStaffKubunQuery				NVARCHAR(MAX)	-- SQL文
	SET @agstrStaffKubunQuery = ''
	IF @IsStaffKubunShain     = 1 
	BEGIN
		SET @agstrStaffKubunQuery = @agstrStaffKubunQuery + ' [M_社員].[社員区分] = 0 '
	END

	IF @IsStaffKubunPartTime  = 1 
	BEGIN
		If @agstrStaffKubunQuery <> '' 
			SET @agstrStaffKubunQuery = @agstrStaffKubunQuery + ' OR '
		SET @agstrStaffKubunQuery = @agstrStaffKubunQuery + ' [M_社員].[社員区分] = 1 '
	END

	IF @IsStaffKubunArbeit    = 1 
	BEGIN
		If @agstrStaffKubunQuery <> '' 
			SET @agstrStaffKubunQuery = @agstrStaffKubunQuery + ' OR '
		SET @agstrStaffKubunQuery = @agstrStaffKubunQuery + ' [M_社員].[社員区分] = 2 '
	END
		
	If @agstrStaffKubunQuery <> '' 
		SET @agstrQuery = @agstrQuery + ' AND ( ' + @agstrStaffKubunQuery + ' ) '

	-- ○退職者表示可否
	If @IsOutputTaishokusha <> 1
		SET @agstrQuery = @agstrQuery + '   AND [M_社員].[退社年月日] >= ''' + @varTargetDateF + ''''
		
	-- ○管理区分1
	If @varKanriKubun1 <> '0'
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[企業CD] = ' + CONVERT(varchar,CONVERT(decimal,Left(@varKanriKubun1,8)))
		SET @agstrQuery = @agstrQuery + ' AND (    [M_社員].[管理区分] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun1,2)))
		SET @agstrQuery = @agstrQuery + '       OR [M_社員].[管理区分2] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun1,2)))
		SET @agstrQuery = @agstrQuery + '       OR [M_社員].[管理区分3] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun1,2)))
		SET @agstrQuery = @agstrQuery + '      )'
	END
	
	-- ○管理区分2
	If @varKanriKubun2 <> '0'
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[企業CD] = ' + CONVERT(varchar,CONVERT(decimal,Left(@varKanriKubun2,8)))
		SET @agstrQuery = @agstrQuery + ' AND (    [M_社員].[管理区分] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun2,2)))
		SET @agstrQuery = @agstrQuery + '       OR [M_社員].[管理区分2] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun2,2)))
		SET @agstrQuery = @agstrQuery + '       OR [M_社員].[管理区分3] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun2,2)))
		SET @agstrQuery = @agstrQuery + '      )'
	END
	
	-- ○管理区分3
	If @varKanriKubun3 <> '0'
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[企業CD] = ' + CONVERT(varchar,CONVERT(decimal,Left(@varKanriKubun3,8)))
		SET @agstrQuery = @agstrQuery + ' AND (    [M_社員].[管理区分] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun3,2)))
		SET @agstrQuery = @agstrQuery + '       OR [M_社員].[管理区分2] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun3,2)))
		SET @agstrQuery = @agstrQuery + '       OR [M_社員].[管理区分3] = ' + CONVERT(varchar,CONVERT(decimal,Right(@varKanriKubun3,2)))
		SET @agstrQuery = @agstrQuery + '      )'
	END

	-- ○従業員コード
	SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] BETWEEN ' + CONVERT(varchar,@numShainCodeFrom) + ' AND ' + CONVERT(varchar,@numShainCodeTo)

	-- ○氏名
	IF @numShainNameSearchKubun = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[氏名] LIKE ''%' + @varShainName + '%'' '
	END
	ELSE IF @numShainNameSearchKubun = 2
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[氏名] = ''' + @varShainName + ''' '
	END
	ELSE If @numShainNameSearchKubun = 3
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[氏名] LIKE ''' + @varShainName + '%'' '
	END
	ELSE If @numShainNameSearchKubun = 4
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [M_社員].[氏名] LIKE ''%' + @varShainName + ''' '
	END


	-- SQL発行
	EXEC dbo.P_EXECSQL @agstrQuery, 'PB_W_DL_B_勤怠F_作成'
	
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
