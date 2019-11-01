/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: VB_応援氏名区分F					 
//  版数		: 001								 
//  機能概要	: ダウンロード用（氏名、区分付）			 			 
//  更新履歴	: 2011/07/29 Ver 11.7.29 新規作成 BY 土井
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_応援氏名区分F]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_応援氏名区分F]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE    VIEW VB_応援氏名区分F

AS

SELECT 
	B_応援F.企業CD	,
	B_応援F.社員CD 	,
	氏名		,
	社員区分	,
	年月日 		,
	B_応援F.店舗CD 	,
	B_応援F.部署CD 	,
	応援開始時間	,
	応援終了時間	,
	実労働時間	,
	単価1時間	,
	単価2時間	,
	単価3時間	,
	単価4時間	,
	残業時間 	,
	人件費 		,
	B_応援F.ﾕｰｻﾞID ,
	B_応援F.更新日付 
	
FROM B_応援F
LEFT JOIN M_社員
  ON B_応援F.企業CD=M_社員.企業CD
 AND B_応援F.社員CD=M_社員.社員CD
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

