if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_勤怠F削除]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_勤怠F削除]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PW_勤怠F削除
	 @intKigyoCd	int			/* 企業CD */
	,@varNengappiF	varchar(10)	/* 年月日F */
	,@varNengappiT	varchar(10)	/* 年月日T */
AS
BEGIN

/************************************************************************
 *  オブジェクト: ストアドプロシージャ
 *  関数名      : dbo.PW_勤怠F削除
 *  機能概要    : B_勤怠F削除時に連動して項目削除するために使用するプロシージャ
 *  引数        : intKigyoCd        : 企業CD
 *              : varNengappiF      : 年月日F
 *              : varNengappiT      : 年月日T
 *  戻値        : 成否
 *  備考        : 
 *  更新履歴    : Rev 13.1.9   No.12_023 データ削除・新規作成 by 吉村
 ************************************************************************/

	DELETE FROM [B_日別実働集計対象]
	WHERE
		[企業CD] = @intKigyoCd AND
		[年月日] BETWEEN @varNengappiF AND @varNengappiT


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
