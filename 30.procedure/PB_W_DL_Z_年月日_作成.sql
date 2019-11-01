if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_W_DL_Z_年月日_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PB_W_DL_Z_年月日_作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE [dbo].[PB_W_DL_Z_年月日_作成]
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
 *  オブジェクト: [PB_W_DL_Z_年月日_作成]
 *  機能概要    : Z_年月日のデータをW_DL_Z_年月日へ登録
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
	DELETE FROM [W_DL_Z_年月日]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時]    = @varCreateDate
	AND [サーバー名]  = @varServerName
	
	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL文

	-- SQL構築
	SET @agstrQuery = ''

	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_DL_Z_年月日] ('
	SET @agstrQuery = @agstrQuery + '    SESSIONID'
	SET @agstrQuery = @agstrQuery + '  , [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [年月日]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + '	SELECT'
	SET @agstrQuery = @agstrQuery + '	     ''' + @varSessionId  + ''' AS [SESSIONID]'
	SET @agstrQuery = @agstrQuery + '	    ,''' + @varCreateDate + ''' AS [作成日時]'
	SET @agstrQuery = @agstrQuery + '	    ,''' + @varServerName + ''' AS [サーバー名]'
	SET @agstrQuery = @agstrQuery + '		, [Z_年月日].[年月日]'
	SET @agstrQuery = @agstrQuery + '	 FROM [Z_年月日] WITH(NOLOCK)'

	SET @agstrQuery = @agstrQuery + '	 WHERE '

	-- 年月日Fromに関して、[対象期間From],[対象期間FromPA]で小さい方を年月日Fromとする
	If @varTargetDateF < @varTargetDateF_PA 
		SET @agstrQuery = @agstrQuery + '	    [Z_年月日].[年月日] >= ''' + @varTargetDateF    + ''''
	Else
		SET @agstrQuery = @agstrQuery + '	    [Z_年月日].[年月日] >= ''' + @varTargetDateF_PA + ''''
		
	SET @agstrQuery = @agstrQuery + '	   AND '
	-- 年月日Toに関して、[対象期間To],[対象期間ToPA]で大きい方を年月日Toとする
	If @varTargetDateF > @varTargetDateF_PA 
		SET @agstrQuery = @agstrQuery + '	    [Z_年月日].[年月日] <= ''' + @varTargetDateT    + ''''
	Else
		SET @agstrQuery = @agstrQuery + '	    [Z_年月日].[年月日] <= ''' + @varTargetDateT_PA + ''''
	
	
	-- SQL発行
	EXEC dbo.P_EXECSQL @agstrQuery, 'PB_W_DL_Z_年月日_作成'
	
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
