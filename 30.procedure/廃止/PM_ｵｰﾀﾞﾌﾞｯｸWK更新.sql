if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_ｵｰﾀﾞﾌﾞｯｸWK更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_ｵｰﾀﾞﾌﾞｯｸWK更新]
GO

--SET QUOTED_IDENTIFIER ON 
--GO
--SET ANSI_NULLS ON 
--GO


--CREATE   PROCEDURE PM_ｵｰﾀﾞﾌﾞｯｸWK更新
--	 @SessionID varchar(20)		/* ｾｯｼｮﾝＩＤ */
--	,@SysDate varchar(19)		/* 作成日時 */
--	,@KigyouCd int			/* 企業CD */
--	,@TenpoCd int			/* 店舗CD */
--	,@HacchuCd int			/* 発注分類 */
--	,@MeisaiData varchar(450)		/* 食材CD（13）・選択区分（1）・優先順位（4） */
--	,@MeisaiCnt int			/* 明細カウント */

--AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PM_ｵｰﾀﾞﾌﾞｯｸWK更新
//  版数	: 001
//  機能概要	:  WM_ｵｰﾀﾞﾌﾞｯｸに新優先順位を更新
//  引数	: 	@SessionID 		ｾｯｼｮﾝＩＤ
			@SysDate		作成日時
			@KigyouCd 		企業CD
			@TenpoCd 		店舗CD
			@HacchuCd 		発注分類CD
			@MeisaiData		食材CD（13）・選択区分（1）・優先順位（4）
			@MeisaiCnt		明細カウント
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/15 	Ver 001 by 大谷
//  更新履歴　: 2001/05/16 	食材CDのタイプ変更による修正   Ver 002 by 大谷
//  更新履歴　: 2006/11/17 	廃止 Rev 6.11.17 by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

--SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
--DECLARE @numShokuzaiCd	 varchar(13)		/* 企業食材CD */
--DECLARE @numSentakuKbn	 numeric(1,0)		/* 選択区分 */
--DECLARE @numYusenjuni	 numeric(4,0)		/* 優先順位 */

--DECLARE @numIdx int				/* ループカウンタ */
--DECLARE @numStart int				/* 開始文字位置 */


/*------------------*/
/*       処理      	     */
/*------------------*/

--SET @numIdx = 1
--SET @numStart = 1
--WHILE @numIdx <= @MeisaiCnt
--BEGIN

--	SET @numShokuzaiCd=REPLACE(SUBSTRING(@MeisaiData,@numStart,13),' ','')	/* 企業食材CD */
--	SET @numSentakuKbn=CONVERT(int,SUBSTRING(@MeisaiData,@numStart+13,1))	/* 選択区分 */
--	SET @numYusenjuni=CONVERT(int,SUBSTRING(@MeisaiData,@numStart+14,4))	/* 優先順位 */


--	UPDATE
--		WM_ｵｰﾀﾞﾌﾞｯｸ
--	SET
--		WM_ｵｰﾀﾞﾌﾞｯｸ.選択		= @numSentakuKbn,
--		WM_ｵｰﾀﾞﾌﾞｯｸ.新優先順位	=(CASE @numYusenjuni WHEN 0 THEN 9999 ELSE @numYusenjuni END)
 
--	WHERE
--		WM_ｵｰﾀﾞﾌﾞｯｸ.SESSIONID 	= @SessionID
--	and 	WM_ｵｰﾀﾞﾌﾞｯｸ.作成日時   	= @SysDate
--	and 	WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD     	= @KigyouCd
--	and 	WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD     	= @TenpoCd
--	and 	WM_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD	= @HacchuCd
--	and 	WM_ｵｰﾀﾞﾌﾞｯｸ.食材CD     	= @numShokuzaiCd


	
--	SET @numIdx = @numIdx + 1
--	SET @numStart =  @numStart + 18

--END


--GO
--SET QUOTED_IDENTIFIER OFF 
--GO
--SET ANSI_NULLS ON 
--GO

