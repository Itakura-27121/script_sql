--*************************************************************
--****** オブジェクト : ビュー [toho].[VM_店舗ｵｰﾀﾞﾌﾞｯｸDL]
--****** 更新履歴 　　: Revision 1.0.0 2001/12/07 新規作成 Yamamura.
--****** 更新履歴 　　: Revision 1.1.0 2002/03/18 業者企業食材をJOIN みやぎ.
--****** 更新履歴 　　: Revision 3.10.15 2003/10/15 JOIN条件を変更 山村.
--****** 更新履歴 　　: Revision 3.12.23 2003/12/23 取扱終了日を過ぎた食材は表示しないように変更 山村.
--****** 更新履歴 　　: Revision 4.1.22 2004/01/22 仕入のない仕入先分は表示しない 山村.
--****** 更新履歴 　　: Revision 4.4.22 2004/04/22 M_企業食材 ⇒VM_企業店舗食材に修正 山村.
--****** 更新履歴 　　: Revision 5.11.25 2005/11/25 配送部門に対応 山村.
--****** 更新履歴 　　: Revision 13.5.13 2013/05/13 未承認食材のオーダーブック登録対応 江崎.
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_店舗ｵｰﾀﾞﾌﾞｯｸDL]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_店舗ｵｰﾀﾞﾌﾞｯｸDL]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE  VIEW VM_店舗ｵｰﾀﾞﾌﾞｯｸDL

AS

SELECT 
	VM_企業店舗食材.企業CD,
	VM_企業店舗食材.店舗CD,
	M_発注分類.発注分類CD,
	VM_企業店舗食材.企業食材CD,
	VM_企業店舗食材.企業食材名称,
	CASE WHEN M_ｵｰﾀﾞﾌﾞｯｸ.食材CD IS NULL THEN 0 ELSE 1 END 選択ﾌﾗｸﾞ,
	CASE WHEN M_ｵｰﾀﾞﾌﾞｯｸ.優先順位=9999 THEN NULL ELSE M_ｵｰﾀﾞﾌﾞｯｸ.優先順位 END 優先順位,
	1 AS 承認ﾌﾗｸﾞ

FROM 
	VM_企業店舗食材 LEFT JOIN M_発注分類
		ON VM_企業店舗食材.企業CD = M_発注分類.企業CD AND VM_企業店舗食材.店舗CD = M_発注分類.店舗CD
	LEFT JOIN M_ｵｰﾀﾞﾌﾞｯｸ 
		ON VM_企業店舗食材.企業CD = M_ｵｰﾀﾞﾌﾞｯｸ.企業CD 
		AND VM_企業店舗食材.店舗CD = M_ｵｰﾀﾞﾌﾞｯｸ.店舗CD
		AND M_発注分類.発注分類CD = M_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD 
		AND VM_企業店舗食材.企業食材CD = M_ｵｰﾀﾞﾌﾞｯｸ.食材CD
--	INNER JOIN M_企業食材 INNER JOIN M_業者企業食材 
--			ON	M_企業食材.企業CD = M_業者企業食材.企業CD 
--			AND case when 新仕入先開始日 <= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
--				then M_企業食材.新食材ID  else M_企業食材.旧食材ID end = M_業者企業食材.食材ID 
--	AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD
--	ON VM_企業店舗食材.企業CD = M_企業食材.企業CD 
--	AND VM_企業店舗食材.企業食材CD = M_企業食材.企業食材CD
--	LEFT JOIN M_店舗仕入先選択 	
--	ON VM_企業店舗食材.企業CD=M_店舗仕入先選択.企業CD
--	AND VM_企業店舗食材.店舗CD=M_店舗仕入先選択.店舗CD
--	AND CASE WHEN 新仕入先開始日 <= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
--		THEN VM_企業店舗食材.新仕入先CD ELSE VM_企業店舗食材.仕入先CD END = M_店舗仕入先選択.仕入先CD 


 
 --  WHERE M_業者企業食材.取扱終了日  >= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
WHERE CASE WHEN 新仕入先開始日 <= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
	  THEN VM_企業店舗食材.新取扱終了日 ELSE VM_企業店舗食材.取扱終了日 END >= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
AND  Not CASE WHEN 新仕入先開始日 <= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
	  THEN VM_企業店舗食材.新仕入先CD ELSE VM_企業店舗食材.仕入先CD END is Null

UNION

SELECT 
	M_業者企業食材.企業CD,
	M_店舗仕入先選択.店舗CD,
	M_発注分類.発注分類CD,
	M_業者企業食材.企業食材CD,
	M_業者企業食材.企業食材名称,
	CASE WHEN M_ｵｰﾀﾞﾌﾞｯｸ.食材CD IS NULL THEN 0 ELSE 1 END 選択ﾌﾗｸﾞ,
	CASE WHEN M_ｵｰﾀﾞﾌﾞｯｸ.優先順位=9999 THEN NULL ELSE M_ｵｰﾀﾞﾌﾞｯｸ.優先順位 END 優先順位,
	0 AS 承認ﾌﾗｸﾞ

FROM 
	M_業者企業食材 INNER JOIN M_店舗仕入先選択 
		ON M_業者企業食材.企業CD=M_店舗仕入先選択.企業CD
		AND M_業者企業食材.業者CD=M_店舗仕入先選択.仕入先CD
	LEFT JOIN M_発注分類
		ON M_店舗仕入先選択.企業CD = M_発注分類.企業CD AND M_店舗仕入先選択.店舗CD = M_発注分類.店舗CD
	LEFT JOIN M_ｵｰﾀﾞﾌﾞｯｸ
		ON M_店舗仕入先選択.企業CD = M_ｵｰﾀﾞﾌﾞｯｸ.企業CD
		AND M_店舗仕入先選択.店舗CD = M_ｵｰﾀﾞﾌﾞｯｸ.店舗CD
		AND M_発注分類.発注分類CD = M_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD
		AND M_業者企業食材.企業食材CD = M_ｵｰﾀﾞﾌﾞｯｸ.食材CD

WHERE CASE WHEN M_業者企業食材.取扱終了日 < M_店舗仕入先選択.取引終了日 THEN M_業者企業食材.取扱終了日
	  ELSE M_店舗仕入先選択.取引終了日 END >= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
	AND ISNULL(M_業者企業食材.企業反映日付, '') = ''
	AND ISNULL(M_業者企業食材.企業食材CD, '') <>''


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

