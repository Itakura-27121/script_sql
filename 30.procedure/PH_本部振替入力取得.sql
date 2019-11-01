SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


DROP  PROCEDURE PH_本部振替入力取得
GO

CREATE  PROCEDURE PH_本部振替入力取得
	 @intKigyouCd int			/* 企業CD */
	,@intHaisoCd int			/* 配送部門CD */
	,@numShokuzaiCd varchar(13)	/* 企業食材CD */
	,@varNohinbi varchar(10)		/* 納品日 */

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PH_本部振替入力取得
//  版数	: 001
//  機能概要	: 地区マスタ・店舗マスタ・発注ファイル・企業店舗食材からデータを取得
//  引数	: 	@intKigyouCd 	企業CD
			@intHaisoCd 		配送部門CD
			@numShokuzaiCd 	企業食材CD
			@varNohinbi		納品日
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/30 	Ver 001 	by 大谷
//  更新履歴　: 2001/05/16 	食材CDのタイプ変更による修正   Ver 002 	by 大谷
//  更新履歴　: 2001/05/21 	振替単価の項目変更による修正  Ver 003 	by 大谷
//  更新履歴　: 2003/05/01 	配送店舗は表示しないように修正  Rev 3.5.1 	by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       処理      	     */
/*------------------*/


	SELECT 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称, 
		Sum(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 1 THEN H_発注F.発注数量 ELSE 0 END) as 発注済量,
		Sum(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.発注数量 ELSE 0 END) as 発注量,
		MAX(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.更新日付 END) as 更新日,
		MAX(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.ID ELSE 0 END) as IDKey,
		振替単価
	FROM 
		((M_地区 
	INNER JOIN M_店舗 
	ON 
		(M_地区.企業CD = M_店舗.企業CD) 
	AND 	(M_地区.地区CD = M_店舗.地区CD)) 

	INNER JOIN VM_企業店舗食材 
	ON 
		(M_店舗.企業CD = VM_企業店舗食材.企業CD) 
	AND 	(M_店舗.店舗CD = VM_企業店舗食材.店舗CD)) 

	LEFT JOIN H_発注F 
	ON 
		(VM_企業店舗食材.企業CD = H_発注F.企業CD) 
	AND 	(VM_企業店舗食材.店舗CD = H_発注F.店舗CD) 
	AND 	(VM_企業店舗食材.配送部門CD = H_発注F.本部配送部門CD) 
	AND 	(VM_企業店舗食材.企業食材CD = H_発注F.企業食材CD)
	AND 	(H_発注F.納品日 =@varNohinbi)

	WHERE 
		VM_企業店舗食材.企業CD=@intKigyouCd 
	AND 	VM_企業店舗食材.企業食材CD=@numShokuzaiCd 
	AND 	VM_企業店舗食材.配送部門CD=@intHaisoCd
	AND 	M_店舗.店舗区分<>2

	GROUP BY 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称, 
		VM_企業店舗食材.振替単価

	ORDER BY 
		M_地区.地区CD, 
		M_店舗.店舗CD



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

