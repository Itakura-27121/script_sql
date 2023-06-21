SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_GetJissekiDataSubQuery
GO

/*CREATE FUNCTION */
CREATE  FUNCTION dbo.fn_GetJissekiDataSubQuery(
	 @strTableName		varchar(50)
	,@strTargetDateFrom	varchar(10)
	,@strTargetDateTo	varchar(10)
	,@strKigyoCdList	varchar(500)
	,@strSqlWhere		NVARCHAR(MAX)
	,@strOtherName		varchar(50) = ''
)
RETURNS NVARCHAR(MAX)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_GetJissekiDataSubQuery
 *	機能概要	: 指定テーブルのサブクエリを返却する
 *	引数		: strTableName		: テーブル名
 *				: strTargetDateFrom	: 取得開始日(YYYY/MM/DD or YYYY/MM or YYYY)
 *				: strTargetDateTo	: 取得終了日(YYYY/MM/DD or YYYY/MM or YYYY)
 *				: strKigyoCdList	: 対象企業CDのカンマ区切り文字列
 *				: strSqlWhere		: SQLのWHERE句用(企業店舗以外で絞込みを行いたい場合ここにAND以降を記載)
 *				: strOtherName		: テーブル別名（省略時はstrTableName)
 *	戻値		: サブクエリSQL
 *	備考		: 
 *	更新履歴	: Rev 11.07.22 新規作成 by 吉村
 *				: Rev 13.2.19  M_ﾃｰﾌﾞﾙ保存企業別期間管理の結合誤りを修正  by 吉村
 *				: Rev 23.6.22  ﾃｰﾌﾞﾙID 桁数変更3→4桁 (help-9713) by tamura
 ************************************************************************/
BEGIN
	-- Declare the return variable here
	DECLARE @intTableId			numeric(4, 0)	--[M_ﾃｰﾌﾞﾙ保存期間管理].[ﾃｰﾌﾞﾙID]
	DECLARE @intBackupKbn		numeric(1, 0)	--[M_ﾃｰﾌﾞﾙ保存期間管理].[保存区分]
	DECLARE @intBackupRange		numeric(3, 0)	--[M_ﾃｰﾌﾞﾙ保存期間管理].[保存期間]
	DECLARE @intDelItemKbn		numeric(1, 0)	--[M_ﾃｰﾌﾞﾙ保存期間管理].[削除項目区分]
	DECLARE @strDelCtlItem		varchar(50)		--[M_ﾃｰﾌﾞﾙ保存期間管理].[削除判断項目]
	DECLARE @strBkTableName		varchar(50)		--[M_ﾃｰﾌﾞﾙ保存期間管理].[BKﾃｰﾌﾞﾙ名,]
	
	DECLARE @intKessanTsuki		int				--M_企業.決算月
	DECLARE @intKessanbi		int				--M_企業.決算日
	DECLARE @intNendoFlg		int				--M_企業.年度ﾌﾗｸﾞ
	DECLARE @intGetsudoFlg		int				--M_企業.月度ﾌﾗｸﾞ
	DECLARE @intFlgKigyobetsu	numeric(1, 0)	--企業別設定有無ﾌﾗｸﾞ
	DECLARE @intBackupKbn_K		numeric(1, 0)	--[M_ﾃｰﾌﾞﾙ保存企業別期間管理].[保存区分]
	DECLARE @intBackupRange_K	numeric(3, 0)	--[M_ﾃｰﾌﾞﾙ保存企業別期間管理].[保存期間]
	
	DECLARE @intFlgJissekiTbl	numeric(1, 0)	--実績テーブル使用区分
	DECLARE @intFlgBackupTbl	numeric(1, 0)	--バックアップテーブル使用区分
	-- 返却サブクエリ用変数
	DECLARE @strSubQuery	NVARCHAR(MAX)
	DECLARE @Cnt int
	DECLARE @NextChar nvarchar(1)
	DECLARE @SaveText nvarchar(max)
	DECLARE @xTargetDateFrom varchar(10)	-- 取得開始日(比較用)
	DECLARE @xTargetDateTo varchar(10)		-- 取得終了日(比較用)
	DECLARE @xBackUpDateFrom varchar(10)	-- バックアップ境界開始日(余裕を見て境界を点でなく範囲で扱う)
	DECLARE @xBackUpDateTo varchar(10)		-- バックアップ境界終了日(同上)
	
	------------------------------------------------------
	-- 『M_ﾃｰﾌﾞﾙ保存期間管理』から設定値を取得
	------------------------------------------------------
	SELECT
		 @intTableId=ﾃｰﾌﾞﾙID
		,@intBackupKbn=保存区分
		,@intBackupRange=保存期間
		,@intDelItemKbn=削除項目区分
		,@strDelCtlItem=削除判断項目
		,@strBkTableName=(CASE WHEN IsNull(M_ﾃｰﾌﾞﾙ保存期間管理.BKﾃｰﾌﾞﾙ名, '') <> '' THEN M_ﾃｰﾌﾞﾙ保存期間管理.BKﾃｰﾌﾞﾙ名 ELSE 'BK_' + M_ﾃｰﾌﾞﾙ保存期間管理.ﾃｰﾌﾞﾙ名 END)
	FROM M_ﾃｰﾌﾞﾙ保存期間管理
	WHERE M_ﾃｰﾌﾞﾙ保存期間管理.ﾃｰﾌﾞﾙ名 = @strTableName
	
	IF @intTableId IS NULL
	BEGIN
		IF @strOtherName = ''
			SET @strSubQuery = @strTableName
		ELSE
			SET @strSubQuery = '(SELECT * FROM ' + @strTableName + ') ' + @strOtherName + ' '
	END
	ELSE
	BEGIN
		SET @intFlgJissekiTbl = 0
		SET @intFlgBackupTbl = 0
		SET @Cnt = 1
		SET @NextChar = ''
		SET @SaveText = ''
		
		WHILE @Cnt <= LEN(@strKigyoCdList)
		BEGIN
			SET @NextChar = SUBSTRING(@strKigyoCdList, @Cnt, 1);
			IF @NextChar = ','
			BEGIN
				IF LEN(@SaveText) > 0
				BEGIN
					SELECT DISTINCT
						 @intKessanTsuki=M_企業.決算月
						,@intKessanbi=M_企業.決算日
						,@intNendoFlg=M_企業.年度ﾌﾗｸﾞ
						,@intGetsudoFlg=M_企業.月度ﾌﾗｸﾞ
						,@intFlgKigyobetsu=(CASE WHEN M_ﾃｰﾌﾞﾙ保存企業別期間管理.ﾃｰﾌﾞﾙID Is Null THEN 0 ELSE 1 END)
						,@intBackupKbn_K=M_ﾃｰﾌﾞﾙ保存企業別期間管理.保存区分
						,@intBackupRange_K=M_ﾃｰﾌﾞﾙ保存企業別期間管理.保存期間
					FROM M_企業
					LEFT JOIN M_ﾃｰﾌﾞﾙ保存企業別期間管理
					  ON M_企業.企業CD = M_ﾃｰﾌﾞﾙ保存企業別期間管理.企業CD
					 AND M_ﾃｰﾌﾞﾙ保存企業別期間管理.ﾃｰﾌﾞﾙID = @intTableId
					WHERE M_企業.企業CD = CAST(@SaveText AS numeric(8, 0))
					-- 企業単位判断処理
					IF @intFlgKigyobetsu = 1
						SET @intBackupRange_K = -1 * @intBackupRange_K
					ELSE
					BEGIN
						SET @intBackupKbn_K = @intBackupKbn
						SET @intBackupRange_K = -1 * @intBackupRange
					END
					SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,-1,GETDATE()), 120),'-','/')
					SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,1,GETDATE()), 120),'-','/')
					IF @intBackupKbn_K = 0
					BEGIN
						-- 年度ごとにバックアップする場合
						--まず取得開始日,取得終了日を年度4桁にする
						SET @xTargetDateFrom = dbo.fn_ConvertToNendo(@strTargetDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
						SET @xTargetDateTo = dbo.fn_ConvertToNendo(@strTargetDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
						--バックアップ境界の開始日,終了日も年度4桁にする
						SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(yy,@intBackupRange_K,@xBackUpDateFrom), 120),'-','/')
						SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(yy,@intBackupRange_K,@xBackUpDateTo), 120),'-','/')
						SET @xBackUpDateFrom = dbo.fn_ConvertToNendo(@xBackUpDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
						SET @xBackUpDateTo = dbo.fn_ConvertToNendo(@xBackUpDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
					END
					ELSE IF @intBackupKbn_K = 1
					BEGIN
						-- 月度ごとにバックアップする場合
						--まず取得開始日,取得終了日を月度7桁にする
						SET @xTargetDateFrom = dbo.fn_ConvertToGetsudo(@strTargetDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg, 0)
						SET @xTargetDateTo = dbo.fn_ConvertToGetsudo(@strTargetDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg, 1)
						--バックアップ境界の開始日,終了日も月度7桁にする
						SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(m,@intBackupRange_K,@xBackUpDateFrom), 120),'-','/')
						SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(m,@intBackupRange_K,@xBackUpDateTo), 120),'-','/')
						SET @xBackUpDateFrom = dbo.fn_GetGetsudo(@xBackUpDateFrom,@intKessanbi,@intGetsudoFlg)
						SET @xBackUpDateTo = dbo.fn_GetGetsudo(@xBackUpDateTo,@intKessanbi,@intGetsudoFlg)
					END
					ELSE IF @intBackupKbn_K = 2
					BEGIN
						-- 日ごとにバックアップする場合
						--まず取得開始日,取得終了日を日付10桁にする
						If LEN(@strTargetDateFrom) = 10
						BEGIN
							SET @xTargetDateFrom = @strTargetDateFrom
							SET @xTargetDateTo = @strTargetDateTo
						END
						If LEN(@strTargetDateFrom) = 7
						BEGIN
							SET @xTargetDateFrom = LEFT(dbo.fn_GetGetsudoHanni2(@strTargetDateFrom,@intKessanbi,@intGetsudoFlg),10)
							SET @xTargetDateTo = RIGHT(dbo.fn_GetGetsudoHanni2(@strTargetDateTo,@intKessanbi,@intGetsudoFlg),10)
						END
						If LEN(@strTargetDateFrom) = 4
						BEGIN
							SET @xTargetDateFrom = LEFT(dbo.fn_GetNendoHanni2(@strTargetDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg),10)
							SET @xTargetDateTo = RIGHT(dbo.fn_GetNendoHanni2(@strTargetDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg),10)
						END
						--バックアップ境界の開始日,終了日も日付10桁にする
						SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,@intBackupRange_K,@xBackUpDateFrom), 120),'-','/')
						SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,@intBackupRange_K,@xBackUpDateTo), 120),'-','/')
					END
					
					IF @intFlgJissekiTbl = 0
					BEGIN
						IF @xTargetDateTo > @xBackUpDateFrom
							SET @intFlgJissekiTbl = 1
					END
					IF @intFlgBackupTbl = 0
					BEGIN
						IF @xTargetDateFrom <= @xBackUpDateTo
							SET @intFlgBackupTbl = 1
					END
					
					SET @SaveText = ''
					IF @intFlgJissekiTbl = 1 AND @intFlgBackupTbl = 1
						BREAK
				END
			END
			ELSE
			BEGIN
				SET @SaveText = @SaveText + SUBSTRING(@strKigyoCdList, @Cnt, 1)
			END
			
			SET @Cnt = @Cnt + 1
		END
		IF LEN(@SaveText) > 0
		BEGIN
			SELECT DISTINCT
				 @intKessanTsuki=M_企業.決算月
				,@intKessanbi=M_企業.決算日
				,@intNendoFlg=M_企業.年度ﾌﾗｸﾞ
				,@intGetsudoFlg=M_企業.月度ﾌﾗｸﾞ
				,@intFlgKigyobetsu=(CASE WHEN M_ﾃｰﾌﾞﾙ保存企業別期間管理.ﾃｰﾌﾞﾙID Is Null THEN 0 ELSE 1 END)
				,@intBackupKbn_K=M_ﾃｰﾌﾞﾙ保存企業別期間管理.保存区分
				,@intBackupRange_K=M_ﾃｰﾌﾞﾙ保存企業別期間管理.保存期間
			FROM M_企業
			LEFT JOIN M_ﾃｰﾌﾞﾙ保存企業別期間管理
			  ON M_企業.企業CD = M_ﾃｰﾌﾞﾙ保存企業別期間管理.企業CD
			 AND M_ﾃｰﾌﾞﾙ保存企業別期間管理.ﾃｰﾌﾞﾙID = @intTableId
			WHERE M_企業.企業CD = CAST(@SaveText AS numeric(8, 0))
			-- 企業単位判断処理
			IF @intFlgKigyobetsu = 1
				SET @intBackupRange_K = -1 * @intBackupRange_K
			ELSE
			BEGIN
				SET @intBackupKbn_K = @intBackupKbn
				SET @intBackupRange_K = -1 * @intBackupRange
			END
			SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,-1,GETDATE()), 120),'-','/')
			SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,1,GETDATE()), 120),'-','/')
			IF @intBackupKbn_K = 0
			BEGIN
				-- 年度ごとにバックアップする場合
				--まず取得開始日,取得終了日を年度4桁にする
				SET @xTargetDateFrom = dbo.fn_ConvertToNendo(@strTargetDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
				SET @xTargetDateTo = dbo.fn_ConvertToNendo(@strTargetDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
				--バックアップ境界の開始日,終了日も年度4桁にする
				SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(yy,@intBackupRange_K,@xBackUpDateFrom), 120),'-','/')
				SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(yy,@intBackupRange_K,@xBackUpDateTo), 120),'-','/')
				SET @xBackUpDateFrom = dbo.fn_ConvertToNendo(@xBackUpDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
				SET @xBackUpDateTo = dbo.fn_ConvertToNendo(@xBackUpDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
			END
			ELSE IF @intBackupKbn_K = 1
			BEGIN
				-- 月度ごとにバックアップする場合
				--まず取得開始日,取得終了日を月度7桁にする
				SET @xTargetDateFrom = dbo.fn_ConvertToGetsudo(@strTargetDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg, 0)
				SET @xTargetDateTo = dbo.fn_ConvertToGetsudo(@strTargetDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg, 1)
				--バックアップ境界の開始日,終了日も月度7桁にする
				SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(m,@intBackupRange_K,@xBackUpDateFrom), 120),'-','/')
				SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(m,@intBackupRange_K,@xBackUpDateTo), 120),'-','/')
				SET @xBackUpDateFrom = dbo.fn_GetGetsudo(@xBackUpDateFrom,@intKessanbi,@intGetsudoFlg)
				SET @xBackUpDateTo = dbo.fn_GetGetsudo(@xBackUpDateTo,@intKessanbi,@intGetsudoFlg)
			END
			ELSE IF @intBackupKbn_K = 2
			BEGIN
				-- 日ごとにバックアップする場合
				--まず取得開始日,取得終了日を日付10桁にする
				If LEN(@strTargetDateFrom) = 10
				BEGIN
					SET @xTargetDateFrom = @strTargetDateFrom
					SET @xTargetDateTo = @strTargetDateTo
				END
				If LEN(@strTargetDateFrom) = 7
				BEGIN
					SET @xTargetDateFrom = LEFT(dbo.fn_GetGetsudoHanni2(@strTargetDateFrom,@intKessanbi,@intGetsudoFlg),10)
					SET @xTargetDateTo = RIGHT(dbo.fn_GetGetsudoHanni2(@strTargetDateTo,@intKessanbi,@intGetsudoFlg),10)
				END
				If LEN(@strTargetDateFrom) = 4
				BEGIN
					SET @xTargetDateFrom = LEFT(dbo.fn_GetNendoHanni2(@strTargetDateFrom,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg),10)
					SET @xTargetDateTo = RIGHT(dbo.fn_GetNendoHanni2(@strTargetDateTo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg),10)
				END
				--バックアップ境界の開始日,終了日も日付10桁にする
				SET @xBackUpDateFrom = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,@intBackupRange_K,@xBackUpDateFrom), 120),'-','/')
				SET @xBackUpDateTo = REPLACE(CONVERT(VARCHAR(10), DATEADD(d,@intBackupRange_K,@xBackUpDateTo), 120),'-','/')
			END
			
			IF @intFlgJissekiTbl = 0
			BEGIN
				IF @xTargetDateTo > @xBackUpDateFrom
					SET @intFlgJissekiTbl = 1
			END
			IF @intFlgBackupTbl = 0
			BEGIN
				IF @xTargetDateFrom <= @xBackUpDateTo
					SET @intFlgBackupTbl = 1
			END
		END
		
		------------------------------------------------------
		-- 返却SQLを生成する
		------------------------------------------------------
		IF @strOtherName = ''
			SET @strOtherName = @strTableName
		
		SET @strSubQuery = ''
		IF (@intFlgJissekiTbl = 1)
		BEGIN
			SET @strSubQuery = @strSubQuery + 'SELECT ' + @strTableName + '.* FROM ' + @strTableName
			SET @strSubQuery = @strSubQuery + ' WHERE 企業CD IN (' + @strKigyoCdList + ')'
			SET @strSubQuery = @strSubQuery + ' ' + @strSqlWhere
		END
		IF (@intFlgJissekiTbl = 1) And (@intFlgBackupTbl = 1)
		BEGIN
			SET @strSubQuery = @strSubQuery + ' UNION ALL '
		END 
		IF (@intFlgBackupTbl = 1)
		BEGIN
			SET @strSubQuery = @strSubQuery + 'SELECT ' + @strBkTableName + '.* FROM ' + @strBkTableName
			SET @strSubQuery = @strSubQuery + ' WHERE 企業CD IN (' + @strKigyoCdList + ')'
			SET @strSubQuery = @strSubQuery + ' ' + @strSqlWhere
		END
		
		SET @strSubQuery = '(' + @strSubQuery + ') ' + @strOtherName + ' '
	END
	RETURN (@strSubQuery)
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

