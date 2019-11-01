if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[P_EXECSQL]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[P_EXECSQL]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE P_EXECSQL
	 @varQuery	NVARCHAR(MAX)
	,@varName	varchar(1000)
AS
/************************************************************************
 *  オブジェクト: [P_EXECSQL]
 *	機能概要	: SQL実行処理
 *	引数		: @varQuery	: 処理SQLクエリ文字列
 *				: @varName	: 処理名（[L_エラーＳＱＬ情報F].[補足情報]登録用）
 *	戻値		: 0:成功、1:エラー
 *  備考        : 
 *  更新履歴    : Rev 16.6.15   No.16_007 ホンダ開発(#208) 新規作成 by 吉村
 ************************************************************************/
BEGIN
	DECLARE @intReturnValue	int
	
	EXEC(@varQuery)
	IF @@error = 0
	BEGIN
		RETURN 0
	END
	ELSE
	BEGIN
		INSERT INTO L_エラーＳＱＬ情報F 
		(
			 [処理SQL]
			,[補足情報]
		) VALUES
		(
			 CONVERT(varchar(8000), @varQuery)
			,@varName
		)
		RAISERROR ('fn_CallSql Failed', -1, -1, @varQuery);  
		RETURN -1
	END

END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

