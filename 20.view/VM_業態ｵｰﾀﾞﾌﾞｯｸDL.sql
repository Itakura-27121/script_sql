--*************************************************************
--****** オブジェクト : ビュー [toho].[VM_業態ｵｰﾀﾞﾌﾞｯｸDL]
--****** 更新履歴 　　: Revision 1.0.0 2001/12/07 新規作成 Yamamura.
--****** 更新履歴 　　: Revision 1.1.0 2002/03/18 業者企業食材をJOIN みやぎ.
--****** 更新履歴 　　: Revision 3.12.23 2003/12/23 取扱終了日を過ぎた食材は表示しないように変更 山村.
--****** 更新履歴 　　: Revision 13.5.13 2013/05/13 未承認食材のオーダーブック登録対応 江崎.
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_業態ｵｰﾀﾞﾌﾞｯｸDL]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_業態ｵｰﾀﾞﾌﾞｯｸDL]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE  VIEW VM_業態ｵｰﾀﾞﾌﾞｯｸDL

AS

SELECT 
	M_企業食材.企業CD,
	M_業態.業態CD,
	M_業態発注分類.発注分類CD,
	M_企業食材.企業食材CD,
	M_企業食材.企業食材名称,
	CASE WHEN M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD IS NULL THEN 0 ELSE 1 END 選択ﾌﾗｸﾞ,
	CASE WHEN M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位=9999 THEN NULL ELSE M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位 END 優先順位,
	1 AS 承認ﾌﾗｸﾞ

FROM 
	M_企業食材 LEFT JOIN M_業態
		ON M_企業食材.企業CD = M_業態.企業CD
	LEFT JOIN M_業態発注分類
		ON M_企業食材.企業CD = M_業態発注分類.企業CD 
		AND M_業態.業態CD = M_業態発注分類.業態CD 
	LEFT JOIN M_業態ｵｰﾀﾞﾌﾞｯｸ 
		ON M_企業食材.企業CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD AND M_業態.業態CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD
		AND M_業態発注分類.発注分類CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD AND M_企業食材.企業食材CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD
	INNER JOIN M_業者企業食材 
		ON  case when 新仕入先開始日 <= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
		then M_企業食材.新食材ID  else M_企業食材.旧食材ID end = M_業者企業食材.食材ID 
		AND M_業者企業食材.企業CD = M_企業食材.企業CD
		AND M_業者企業食材.企業食材CD = M_企業食材.企業食材CD
WHERE M_業者企業食材.取扱終了日>=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

UNION

SELECT 
	M_業者企業食材.企業CD,
	M_業態.業態CD,
	M_業態発注分類.発注分類CD,
	M_業者企業食材.企業食材CD,
	M_業者企業食材.企業食材名称,
	CASE WHEN M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD IS NULL THEN 0 ELSE 1 END 選択ﾌﾗｸﾞ,
	CASE WHEN M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位=9999 THEN NULL ELSE M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位 END 優先順位,
	0 AS 承認ﾌﾗｸﾞ

FROM 
	M_業者企業食材 LEFT JOIN M_業態
		ON M_業者企業食材.企業CD = M_業態.企業CD
	LEFT JOIN M_業態発注分類
		ON M_業者企業食材.企業CD = M_業態発注分類.企業CD 
		AND M_業態.業態CD = M_業態発注分類.業態CD 
	LEFT JOIN M_業態ｵｰﾀﾞﾌﾞｯｸ 
		ON M_業者企業食材.企業CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD AND M_業態.業態CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD
		AND M_業態発注分類.発注分類CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD AND M_業者企業食材.企業食材CD = M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD
WHERE M_業者企業食材.取扱終了日>=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
	AND ISNULL(M_業者企業食材.企業反映日付, '') = ''
	AND ISNULL(M_業者企業食材.企業食材CD, '') <>''


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

