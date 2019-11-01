if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_食材別仕入高推移表]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_食材別仕入高推移表]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE    PROCEDURE PS_食材別仕入高推移表
	 @SessionID varchar(20)			/* ｾｯｼｮﾝＩＤ */
	,@SysDate varchar(19)			/* 作成日時 */
	,@KigyouCd int					/* 企業CD */
	,@TenpoCd varchar(500)			/* 店舗CD */
	,@BunruiCd varchar(200)			/* 分類CD */
	,@KaishiYM1 varchar(7)			/* 開始年月 */
	,@KaishiYM2 varchar(7)			/* 開始年月 */
	,@KaishiYM3 varchar(7)			/* 開始年月 */
	,@KaishiYM4 varchar(7)			/* 開始年月 */
	,@KaishiYM5 varchar(7)			/* 開始年月 */
	,@KaishiYM6 varchar(7)			/* 開始年月 */
	,@KaishiYM7 varchar(7)			/* 開始年月 */
	,@KaishiYM8 varchar(7)			/* 開始年月 */
	,@KaishiYM9 varchar(7)			/* 開始年月 */
	,@KaishiYM10 varchar(7)			/* 開始年月 */
	,@KaishiYM11 varchar(7)			/* 開始年月 */
	,@KaishiYM12 varchar(7)			/* 開始年月 */
	,@KaishiM1 int     				/* 開始月 */
	,@KaishiM2 int 					/* 開始月 */
	,@KaishiM3 int 					/* 開始月 */
	,@KaishiM4 int 					/* 開始月 */
	,@KaishiM5 int 					/* 開始月 */
	,@KaishiM6 int 					/* 開始月 */
	,@KaishiM7 int 					/* 開始月 */
	,@KaishiM8 int 					/* 開始月 */
	,@KaishiM9 int 					/* 開始月 */
	,@KaishiM10 int 				/* 開始月 */
	,@KaishiM11 int 				/* 開始月 */
	,@KaishiM12 int 				/* 開始月 */
	,@Honbu int						/* 本店区分 ０：本店 １：店舗  */
	,@AllSyubetu int				/* 分類選択種別 ０：全選択 １：選択指定  */
	,@SyuSyubetu int				/* 集計種別 ０：地区 １：業態  */
	,@SyubetuNm varchar(4)			/* 種別 (地区/業態)  */
	,@Hyouji int					/*0:総合計有り 1:総合計無し  */
	,@Meisai int					/*0:店舗 1:部門 2:店舗/部門 3:無  */
	,@SyokuzaiFrom varchar(13)		/* 食材CD_FROM */
	,@SyokuzaiTo varchar(13)		/* 食材CD_To*/
	,@SyokuzaiNm varchar(50)		/* 食材名称 */
	,@Chikukei int					/* 地区/業態計 0:有,1:無  */
	,@Jiseki int					/* 実績種別 0:金額,1:数量 → 追加 */
	,@selShiire int					/* 仕入先CD → 追加 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PS_食材別仕入高推移表
//  版数	: 1.1.0
//  機能概要	:  WS_食材別仕入高推移表を更新
//  引数	: 	@SessionID 		ｾｯｼｮﾝＩＤ
			@SysDate		作成日時
			@KigyouCd 		企業CD
			@TenpoCd int	店舗CD
			@BunruiCd 		分類CD
			@KaishiYM1 		開始年月
			@KaishiYM2 		開始年月
			@KaishiYM3 		開始年月
			@KaishiYM4 		開始年月
			@KaishiYM5 		開始年月
			@KaishiYM6 		開始年月
			@KaishiYM7 		開始年月
			@KaishiYM8 		開始年月
			@KaishiYM9 		開始年月
			@KaishiYM10 	開始年月
			@KaishiYM11 	開始年月
			@KaishiYM12 	開始年月
			@KaishiM1 		開始月
			@KaishiM2 		開始月
			@KaishiM3 		開始月
			@KaishiM4 		開始月
			@KaishiM5 		開始月
			@KaishiM6 		開始月
			@KaishiM7 		開始月
			@KaishiM8 		開始月
			@KaishiM9 		開始月
			@KaishiM10 		開始月
			@KaishiM11 		開始月
			@KaishiM12 		開始月
			@Honbu int		区分 ０：本店 １：店舗
			@AllSyubetu	 	種別 ０：全選択 １：選択指定
			@SyuSyubetu 	種別 ０：地区 １：業態 
			@SyubetuNm		種別 (地区/業態)
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/04/11 	Ver 001 by 白石
//  更新履歴　: 2002/02/12 	Rev1.1.0 ファイル作成SQL(レスポンス改善)、合計明細作成等大幅変更 By　Yamaguchi
//  更新履歴　: 2002/04/04 	Rev 1.2.0 表示条件追加 by 宮城
//  更新履歴　: 2003/10/14 	Rev 3.10.27 部門対応 by 山村
//  更新履歴　: 2003/12/23 	Rev 3.12.23 抽出条件追加対応 by toho大森
//  更新履歴　: 2004/08/23 	Rev 4.8.23 抽出条件追加対応 by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/

DECLARE @numTenpoCD	 numeric(4,0)				/* 店舗CD */
DECLARE @strSiireYM	 varchar(7)					/* 仕入年月 */
DECLARE @numSiiresu	 numeric(11,0)			/* 仕入実績数量 */
DECLARE @strTenpoNm	 varchar(50)				/* 店舗名称 */
DECLARE @numGyoutaiCD 	 numeric(4,0)		/* 業態CD */
DECLARE @numTikuCD	 numeric(4,0)				/* 地区CD */
DECLARE @strTikuNM	 varchar(30)				/* 地区名称 */
DECLARE @strGyoutaiNM 	 varchar(30)		/* 業態名称 */
DECLARE @numBunruiCD1	 numeric(4,0)			/* 大分類CD */
DECLARE @numBunruiCD2	 numeric(4,0)			/* 中分類CD */
DECLARE @numSyokuzaiCD	 varchar(13)		/* 食材CD */
DECLARE @strSyokuzaiNm	 varchar(30)		/* 食材名称 */
DECLARE @numSire01 	 numeric(11,0)			/* 仕入数０１ */
DECLARE @numSire02 	 numeric(11,0)			/* 仕入数０２ */
DECLARE @numSire03 	 numeric(11,0)			/* 仕入数０３ */
DECLARE @numSire04 	 numeric(11,0)			/* 仕入数０４ */
DECLARE @numSire05 	 numeric(11,0)			/* 仕入数０５ */
DECLARE @numSire06 	 numeric(11,0)			/* 仕入数０６ */
DECLARE @numSire07 	 numeric(11,0)			/* 仕入数０７ */
DECLARE @numSire08 	 numeric(11,0)			/* 仕入数０８ */
DECLARE @numSire09 	 numeric(11,0)			/* 仕入数０９ */
DECLARE @numSire10 	 numeric(11,0)			/* 仕入数１０ */
DECLARE @numSire11 	 numeric(11,0)			/* 仕入数１１ */
DECLARE @numSire12 	 numeric(11,0)			/* 仕入数１２ */
DECLARE @numSire01R 	 numeric(11,0)		/* 仕入数０１（読込データ） */
DECLARE @numSire02R 	 numeric(11,0)		/* 仕入数０２（読込データ） */
DECLARE @numSire03R 	 numeric(11,0)		/* 仕入数０３（読込データ） */
DECLARE @numSire04R 	 numeric(11,0)		/* 仕入数０４（読込データ） */
DECLARE @numSire05R 	 numeric(11,0)		/* 仕入数０５（読込データ） */
DECLARE @numSire06R 	 numeric(11,0)		/* 仕入数０６（読込データ） */
DECLARE @numSire07R		 numeric(11,0)		/* 仕入数０７（読込データ） */
DECLARE @numSire08R 	 numeric(11,0)		/* 仕入数０８（読込データ） */
DECLARE @numSire09R 	 numeric(11,0)		/* 仕入数０９（読込データ） */
DECLARE @numSire10R 	 numeric(11,0)		/* 仕入数１０（読込データ） */
DECLARE @numSire11R 	 numeric(11,0)		/* 仕入数１１（読込データ） */
DECLARE @numSire12R 	 numeric(11,0)		/* 仕入数１２（読込データ） */
DECLARE @numChkCd	 int			/* */ 
DECLARE @intError int				/* エラーコード */


DECLARE @numIdx int				/* ループカウンタ */
DECLARE @numStart int				/* 開始文字位置 */

DECLARE @agstrQuery		varchar(8000)	--SQL文字列
DECLARE @agstrWhere		varchar(8000)	--SQL文字列

DECLARE @cnt 	 numeric(11,0)

DECLARE @NowYMD	 	varchar(10)		/* システム日付(YYYY/MM/DD) */

/*------------------*/
/*       処理      	     */
/*------------------*/
BEGIN TRANSACTION
--	set @TenpoCd = replace(@TenpoCd,'.',',')
--	set @BunruiCd = replace(@BunruiCd,'.',',')

	set @NowYMD = convert(varchar,year(getdate()))+'/'+convert(varchar,month(getdate()))+'/'+convert(varchar,day(getdate()))

IF @Meisai <> 0 AND @Meisai <> 3
BEGIN	
	set	@agstrQuery = 'INSERT INTO WS_食材別仕入高推移 '

	-- 単価表示対応 → 追加
	set	@agstrQuery = @agstrQuery + '	SELECT MAIN.*,単価 '
	set	@agstrQuery = @agstrQuery + 'FROM '
	set	@agstrQuery = @agstrQuery + '(SELECT '

	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
	set	@agstrQuery = @agstrQuery + 	@SessionID + ' as SESSIONID,'
	set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''' as 作成日時,'

	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrQuery = @agstrQuery + '	M_地区.地区CD,'
			set	@agstrQuery = @agstrQuery + '	MAX(M_地区.地区名称) as 地区名,'
		end
	else
		begin
			set	@agstrQuery = @agstrQuery + '	M_業態.業態CD,'
			set	@agstrQuery = @agstrQuery + '	MAX(M_業態.業態名称) as 業態名,'
		end

	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_店舗.店舗名称) as 店舗名,'
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.部門CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_部門.部門名称) as 部門名,'

	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.大分類CD) as 大分類CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.中分類CD) as 中分類CD,'
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業食材CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.企業食材名称) as 食材名,'

	if @Honbu = 3 
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	else
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end

	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ' as 月01,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ' as 月02,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ' as 月03,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ' as 月04,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ' as 月05,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ' as 月06,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ' as 月07,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ' as 月08,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ' as 月09,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ' as 月10,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ' as 月11,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ' as 月12,'
	set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''' as 種別'
	set	@agstrQuery = @agstrQuery + ' FROM '	
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F INNER JOIN M_店舗 '
	set	@agstrQuery = @agstrQuery + '   ON  M_店舗.店舗CD=S_仕入月次実績F.店舗CD '
	set	@agstrQuery = @agstrQuery + '	AND M_店舗.企業CD=S_仕入月次実績F.企業CD '
	set	@agstrQuery = @agstrQuery + '   INNER JOIN M_企業食材 '
	set	@agstrQuery = @agstrQuery + '	ON  M_企業食材.企業CD=S_仕入月次実績F.企業CD '
	set	@agstrQuery = @agstrQuery + '	AND M_企業食材.企業食材CD=S_仕入月次実績F.企業食材CD '
	
	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrQuery = @agstrQuery + 'INNER JOIN M_地区	'
			set	@agstrQuery = @agstrQuery + 'ON	 M_地区.企業CD=S_仕入月次実績F.企業CD '
			set	@agstrQuery = @agstrQuery + 'AND M_地区.地区CD=M_店舗.地区CD '
		end
	else
		begin
			set	@agstrQuery = @agstrQuery + 'INNER JOIN M_業態	'
			set	@agstrQuery = @agstrQuery + 'ON  M_業態.企業CD=S_仕入月次実績F.企業CD '
			set	@agstrQuery = @agstrQuery + 'AND M_業態.業態CD=M_店舗.業態CD '
		end

	set	@agstrQuery = @agstrQuery + '	LEFT JOIN M_部門 '
	set	@agstrQuery = @agstrQuery + '	ON  M_部門.企業CD=S_仕入月次実績F.企業CD '
	set	@agstrQuery = @agstrQuery + '   AND M_部門.店舗CD=S_仕入月次実績F.店舗CD '
	set	@agstrQuery = @agstrQuery + '	AND M_部門.部門CD=S_仕入月次実績F.部門CD '
	set	@agstrWhere = 'WHERE '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
	
	-- 店舗指定時
	if @TenpoCd <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.店舗CD IN (' +  @TenpoCd + ') AND '

	-- 仕入先指定時
	if @selShiire <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入先CD=' + convert(varchar,@selShiire) + ' AND '

	-- 分類指定時
	if @BunruiCd <> '0'
		set	@agstrWhere = @agstrWhere + '	M_企業食材.大分類CD IN (' + @BunruiCd + ') AND'

	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '

	-- 期間指定対応 → 追加
	if @KaishiYM12 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''
	else if @KaishiYM11 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM11 + ''''
	else if @KaishiYM10 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM10 + ''''
	else if @KaishiYM9 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM9 + ''''
	else if @KaishiYM8 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM8 + ''''
	else if @KaishiYM7 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM7 + ''''
	else if @KaishiYM6 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM6 + ''''
	else if @KaishiYM5 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM5 + ''''
	else if @KaishiYM4 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM4 + ''''
	else if @KaishiYM3 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM3 + ''''
	else if @KaishiYM2 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM2 + ''''
	else if @KaishiYM1 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM1 + ''''
	

	set @agstrWhere = @agstrWhere + '   AND M_企業食材.企業食材名称 LIKE ''%' + @SyokuzaiNm + '%'' '
	if @SyokuzaiFrom <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD >= ''' + @SyokuzaiFrom + ''''
	if @SyokuzaiTo <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD <= ''' + @SyokuzaiTo + ''''

	set	@agstrWhere = @agstrWhere + ' group by '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.店舗CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.部門CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業食材CD,'

	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrWhere = @agstrWhere + '	M_地区.地区CD'
	else
		set	@agstrWhere = @agstrWhere + '	M_業態.業態CD'

	-- 単価表示対応 → 追加
	set	@agstrWhere = @agstrWhere + '	) MAIN '
	set	@agstrWhere = @agstrWhere + '	LEFT JOIN ( '

	set	@agstrWhere = @agstrWhere + 'SELECT VM_企業店舗食材.企業CD,M_店舗.店舗CD,VM_企業店舗食材.企業食材CD, '

	if @Honbu = 3 
	    begin
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END END AS 単価 '
	    end
	else
	    begin
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END END AS 単価 '
	    end

	set	@agstrWhere = @agstrWhere + 'FROM VM_企業店舗食材 '
	set	@agstrWhere = @agstrWhere + 'LEFT JOIN M_店舗 ON VM_企業店舗食材.企業CD=M_店舗.企業CD '
	set	@agstrWhere = @agstrWhere + 'AND VM_企業店舗食材.店舗CD=M_店舗.店舗CD) '
	set	@agstrWhere = @agstrWhere + 'SUB '
	set	@agstrWhere = @agstrWhere + '	ON  SUB.企業CD = MAIN.企業CD '
	set	@agstrWhere = @agstrWhere + '   AND SUB.店舗CD=MAIN.店舗CD '
	set	@agstrWhere = @agstrWhere + '   AND SUB.企業食材CD=MAIN.企業食材CD '
	-- 単価表示対応 → 追加：ここまで

	execute(@agstrQuery+@agstrWhere)

	SET @intError = @@error
		/* エラー時処理*/
	IF @intError <> 0  GOTO Error_RollBack
END


IF @Meisai <> 1 AND @Meisai <> 3
BEGIN	
	set	@agstrQuery = 'INSERT INTO WS_食材別仕入高推移 '

	-- 単価表示対応 → 追加
	set	@agstrQuery = @agstrQuery + '	SELECT MAIN.*,単価 '
	set	@agstrQuery = @agstrQuery + 'FROM '
	set	@agstrQuery = @agstrQuery + '(SELECT '

	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
	set	@agstrQuery = @agstrQuery + 	@SessionID + ' as SESSIONID,'
	set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''' as 作成日時,'
	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrQuery = @agstrQuery + '	M_地区.地区CD,'
			set	@agstrQuery = @agstrQuery + '	MAX(M_地区.地区名称) as 地区名,'
		end
	else
		begin
			set	@agstrQuery = @agstrQuery + '	M_業態.業態CD,'
			set	@agstrQuery = @agstrQuery + '	MAX(M_業態.業態名称) as 業態名,'
		end
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.店舗CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_店舗.店舗名称) as 店舗名,'
	set	@agstrQuery = @agstrQuery + '	99999 as 部門CD,'
	set	@agstrQuery = @agstrQuery + '	'''' as 部門名,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.大分類CD) as 大分類CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.中分類CD) as 中分類CD,'
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業食材CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.企業食材名称) as 食材名,'

	if @Honbu = 3 
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	else
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ' as 月01,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ' as 月02,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ' as 月03,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ' as 月04,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ' as 月05,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ' as 月06,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ' as 月07,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ' as 月08,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ' as 月09,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ' as 月10,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ' as 月11,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ' as 月12,'
	set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''' as 種別'
	set	@agstrQuery = @agstrQuery + ' FROM '	
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F,M_店舗,M_企業食材,'
	
	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrQuery = @agstrQuery + 'M_地区	'
	else
		set	@agstrQuery = @agstrQuery + 'M_業態	'
		
	set	@agstrWhere = 'WHERE '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
	
	-- 店舗指定時
	if @TenpoCd <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.店舗CD IN (' + @TenpoCd + ') AND '

	set	@agstrWhere = @agstrWhere + '	M_店舗.店舗CD=S_仕入月次実績F.店舗CD AND'
	set	@agstrWhere = @agstrWhere + '	M_店舗.企業CD=S_仕入月次実績F.企業CD AND'

	-- 仕入先指定時
	if @selShiire <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入先CD=' + convert(varchar,@selShiire) + ' AND '

	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrWhere = @agstrWhere + '	M_地区.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrWhere = @agstrWhere + '	M_地区.地区CD=M_店舗.地区CD AND'
		end
	else
		begin
			set	@agstrWhere = @agstrWhere + '	M_業態.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrWhere = @agstrWhere + '	M_業態.業態CD=M_店舗.業態CD AND'
		end

	set	@agstrWhere = @agstrWhere + '	M_企業食材.企業CD=S_仕入月次実績F.企業CD AND'
	set	@agstrWhere = @agstrWhere + '	M_企業食材.企業食材CD=S_仕入月次実績F.企業食材CD AND'

	-- 分類指定時
	if @BunruiCd <> '0'
		set	@agstrWhere = @agstrWhere + '	M_企業食材.大分類CD IN (' + @BunruiCd + ') AND'

	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '

	-- 期間指定対応 → 追加
	if @KaishiYM12 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''
	else if @KaishiYM11 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM11 + ''''
	else if @KaishiYM10 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM10 + ''''
	else if @KaishiYM9 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM9 + ''''
	else if @KaishiYM8 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM8 + ''''
	else if @KaishiYM7 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM7 + ''''
	else if @KaishiYM6 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM6 + ''''
	else if @KaishiYM5 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM5 + ''''
	else if @KaishiYM4 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM4 + ''''
	else if @KaishiYM3 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM3 + ''''
	else if @KaishiYM2 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM2 + ''''
	else if @KaishiYM1 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM1 + ''''

	set @agstrWhere = @agstrWhere + '   AND M_企業食材.企業食材名称 LIKE ''%' + @SyokuzaiNm + '%'' '
	if @SyokuzaiFrom <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD >= ''' + @SyokuzaiFrom + ''''
	if @SyokuzaiTo <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD <= ''' + @SyokuzaiTo + ''''

	set	@agstrWhere = @agstrWhere + ' group by '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.店舗CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業食材CD,'

	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrWhere = @agstrWhere + '	M_地区.地区CD'
	else
		set	@agstrWhere = @agstrWhere + '	M_業態.業態CD'

	-- 単価表示対応 → 追加
	set	@agstrWhere = @agstrWhere + '	) MAIN '
	set	@agstrWhere = @agstrWhere + '	LEFT JOIN ( '

	set	@agstrWhere = @agstrWhere + 'SELECT VM_企業店舗食材.企業CD,M_店舗.店舗CD,VM_企業店舗食材.企業食材CD, '

	if @Honbu = 3 
	    begin
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END END AS 単価 '
	    end
	else
	    begin
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END END AS 単価 '
	    end

	set	@agstrWhere = @agstrWhere + 'FROM VM_企業店舗食材 '
	set	@agstrWhere = @agstrWhere + 'LEFT JOIN M_店舗 ON VM_企業店舗食材.企業CD=M_店舗.企業CD '
	set	@agstrWhere = @agstrWhere + 'AND VM_企業店舗食材.店舗CD=M_店舗.店舗CD) '
	set	@agstrWhere = @agstrWhere + 'SUB '
	set	@agstrWhere = @agstrWhere + '	ON  SUB.企業CD = MAIN.企業CD '
	set	@agstrWhere = @agstrWhere + '   AND SUB.店舗CD=MAIN.店舗CD '
	set	@agstrWhere = @agstrWhere + '   AND SUB.企業食材CD=MAIN.企業食材CD '


	execute(@agstrQuery+@agstrWhere)

	SET @intError = @@error
		/* エラー時処理*/
	IF @intError <> 0  GOTO Error_RollBack
END
--**************************************************************
-- 合計用明細作成
--**************************************************************
--IF @Hyouji < 2 AND (CHARINDEX(',',@TenpoCd) <> 0 or @TenpoCd = 0)
IF @Chikukei = 0
BEGIN	
--	set	@agstrQuery = @agstrQuery + ' UNION ALL '

	set	@agstrQuery = 'INSERT INTO WS_食材別仕入高推移 '

	-- 単価表示対応 → 追加
	set	@agstrQuery = @agstrQuery + '	SELECT MAIN.*,単価 '
	set	@agstrQuery = @agstrQuery + 'FROM '
	set	@agstrQuery = @agstrQuery + '(SELECT '

	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
	set	@agstrQuery = @agstrQuery + 	@SessionID + ' as SESSIONID,'
	set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''' as 作成日時,'

	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrQuery = @agstrQuery + '	M_地区.地区CD,'
			set	@agstrQuery = @agstrQuery + '	MAX(M_地区.地区名称) as 地区名,'
			set	@agstrQuery = @agstrQuery + '	99999 as 地区合計CD,'
			set	@agstrQuery = @agstrQuery + '''地区合計'' as 地区合計名,'
		end
	else
		begin
			set	@agstrQuery = @agstrQuery + '	M_業態.業態CD,'
			set	@agstrQuery = @agstrQuery + '	MAX(M_業態.業態名称) as 業態名,'
			set	@agstrQuery = @agstrQuery + '	99999 as 業態合計CD,'
			set	@agstrQuery = @agstrQuery + '''業態合計'' as 業態合計名,'
		end
	set	@agstrQuery = @agstrQuery + '	99999 as 部門CD,'
	set	@agstrQuery = @agstrQuery + '	'''' as 部門名,'

	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.大分類CD) as 大分類CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.中分類CD) as 中分類CD,'
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業食材CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.企業食材名称) as 食材名,'
	if @Honbu = 3 
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	else
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)

			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ' as 月01,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ' as 月02,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ' as 月03,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ' as 月04,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ' as 月05,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ' as 月06,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ' as 月07,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ' as 月08,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ' as 月09,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ' as 月10,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ' as 月11,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ' as 月12,'
	set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''' as 種別'
	set	@agstrQuery = @agstrQuery + ' FROM '	
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F,M_店舗,M_企業食材,'
	
	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrQuery = @agstrQuery + 'M_地区	'
	else
		set	@agstrQuery = @agstrQuery + 'M_業態	'
		
	set	@agstrWhere = 'WHERE '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
	
	-- 店舗指定時
	if @TenpoCd <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.店舗CD IN (' + @TenpoCd + ') AND '

	set	@agstrWhere = @agstrWhere + '	M_店舗.店舗CD=S_仕入月次実績F.店舗CD AND'
	set	@agstrWhere = @agstrWhere + '	M_店舗.企業CD=S_仕入月次実績F.企業CD AND'

	-- 仕入先指定時
	if @selShiire <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入先CD=' + convert(varchar,@selShiire) + ' AND '

	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrWhere = @agstrWhere + '	M_地区.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrWhere = @agstrWhere + '	M_地区.地区CD=M_店舗.地区CD AND'
		end
	else
		begin
			set	@agstrWhere = @agstrWhere + '	M_業態.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrWhere = @agstrWhere + '	M_業態.業態CD=M_店舗.業態CD AND'
		end

	set	@agstrWhere = @agstrWhere + '	M_企業食材.企業CD=S_仕入月次実績F.企業CD AND'
	set	@agstrWhere = @agstrWhere + '	M_企業食材.企業食材CD=S_仕入月次実績F.企業食材CD AND'

	-- 分類指定時
	if @BunruiCd <> '0'
		set	@agstrWhere = @agstrWhere + '	M_企業食材.大分類CD IN (' + @BunruiCd + ') AND'

	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '

	-- 期間指定対応 → 追加
	if @KaishiYM12 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''
	else if @KaishiYM11 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM11 + ''''
	else if @KaishiYM10 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM10 + ''''
	else if @KaishiYM9 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM9 + ''''
	else if @KaishiYM8 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM8 + ''''
	else if @KaishiYM7 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM7 + ''''
	else if @KaishiYM6 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM6 + ''''
	else if @KaishiYM5 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM5 + ''''
	else if @KaishiYM4 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM4 + ''''
	else if @KaishiYM3 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM3 + ''''
	else if @KaishiYM2 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM2 + ''''
	else if @KaishiYM1 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM1 + ''''


	set @agstrWhere = @agstrWhere + '   AND M_企業食材.企業食材名称 LIKE ''%' + @SyokuzaiNm + '%'' '
	if @SyokuzaiFrom <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD >= ''' + @SyokuzaiFrom + ''''
	if @SyokuzaiTo <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD <= ''' + @SyokuzaiTo + ''''

	set	@agstrWhere = @agstrWhere + ' group by '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業食材CD,'

	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrWhere = @agstrWhere + '	M_地区.地区CD'
	else
		set	@agstrWhere = @agstrWhere + '	M_業態.業態CD'

	-- 単価表示対応 → 追加
	set	@agstrWhere = @agstrWhere + '	) MAIN '
	set	@agstrWhere = @agstrWhere + '	LEFT JOIN ( '

	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrWhere = @agstrWhere + 'SELECT VM_企業店舗食材.企業CD,M_店舗.地区CD,VM_企業店舗食材.企業食材CD, '
	else
		set	@agstrWhere = @agstrWhere + 'SELECT VM_企業店舗食材.企業CD,M_店舗.業態CD,VM_企業店舗食材.企業食材CD, '

	if @Honbu = 3 
	    begin
		set	@agstrWhere = @agstrWhere + 'AVG(CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END END) AS 単価 '
	    end
	else
	    begin
		set	@agstrWhere = @agstrWhere + 'AVG(CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END END) AS 単価 '
	    end

	set	@agstrWhere = @agstrWhere + 'FROM VM_企業店舗食材 '
	set	@agstrWhere = @agstrWhere + 'LEFT JOIN M_店舗 ON VM_企業店舗食材.企業CD=M_店舗.企業CD '
	set	@agstrWhere = @agstrWhere + 'AND VM_企業店舗食材.店舗CD=M_店舗.店舗CD '

	-- 地区指定時
	if @SyuSyubetu = 0
	    begin
		set	@agstrWhere = @agstrWhere + 'GROUP BY VM_企業店舗食材.企業CD,M_店舗.地区CD,VM_企業店舗食材.企業食材CD) '
		set	@agstrWhere = @agstrWhere + 'SUB '
		set	@agstrWhere = @agstrWhere + '	ON  SUB.企業CD = MAIN.企業CD '
		set	@agstrWhere = @agstrWhere + '   AND SUB.地区CD=MAIN.地区CD '
	    end
	else
	    begin
		set	@agstrWhere = @agstrWhere + 'GROUP BY VM_企業店舗食材.企業CD,M_店舗.業態CD,VM_企業店舗食材.企業食材CD) '
		set	@agstrWhere = @agstrWhere + 'SUB '
		set	@agstrWhere = @agstrWhere + '	ON  SUB.企業CD = MAIN.企業CD '
		set	@agstrWhere = @agstrWhere + '   AND SUB.業態CD=MAIN.業態CD '
	    end

	set	@agstrWhere = @agstrWhere + '   AND SUB.企業食材CD=MAIN.企業食材CD '

--	print @agstrWhere
	execute(@agstrQuery+@agstrWhere)

	SET @intError = @@error
		/* エラー時処理*/
	IF @intError <> 0  GOTO Error_RollBack

END
--**************************************************************
-- 総合計用明細作成
--**************************************************************
--IF @Hyouji = 1
--BEGIN
--	set	@agstrQuery = @agstrQuery + ' UNION ALL '
--END

IF @Hyouji = 0
BEGIN
	set	@agstrQuery = 'INSERT INTO WS_食材別仕入高推移 '

	-- 単価表示対応 → 追加
	set	@agstrQuery = @agstrQuery + '	SELECT MAIN.*,単価 '
	set	@agstrQuery = @agstrQuery + 'FROM '
	set	@agstrQuery = @agstrQuery + '(SELECT '

	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業CD,'
	set	@agstrQuery = @agstrQuery + 	@SessionID + ' as SESSIONID,'
	set	@agstrQuery = @agstrQuery + '''' +	@SysDate + ''' as 作成日時,'
	set	@agstrQuery = @agstrQuery + '	99999 as 総合計CD地区,'
	set	@agstrQuery = @agstrQuery + '''総合計'' as 総合計地区,'
	set	@agstrQuery = @agstrQuery + '	99999 as 総合計CD店,'
	set	@agstrQuery = @agstrQuery + '''総合計'' as 総合計店,'
	set	@agstrQuery = @agstrQuery + '	99999 as 総合計CD部門,'
	set	@agstrQuery = @agstrQuery + '	'''' as 総合計部門,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.大分類CD) as 大分類CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.中分類CD) as 中分類CD,'
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F.企業食材CD,'
	set	@agstrQuery = @agstrQuery + '	MAX(M_企業食材.企業食材名称) as 食材名,'
	if @Honbu = 3 
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	else
		begin
			-- 実績種別切替対応 → 追加
			-- 実績種別=0(金額)
			if @Jiseki = 0
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.店舗仕入実績金額 else 0 end) as s12,'
			    end
			-- 実績種別=1(数量)
			else
			    begin
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM1 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s1,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM2 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s2,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM3 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s3,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM4 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s4,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM5 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s5,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM6 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s6,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM7 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s7,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM8 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s8,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM9 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s9,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM10 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s10,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM11 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s11,'
				set	@agstrQuery = @agstrQuery + '	sum(case when S_仕入月次実績F.仕入年月 = ''' + @KaishiYM12 + ''' then S_仕入月次実績F.仕入実績数量 else 0 end) as s12,'
			    end
		end
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM1) + ' as 月01,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM2) + ' as 月02,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM3) + ' as 月03,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM4) + ' as 月04,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM5) + ' as 月05,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM6) + ' as 月06,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM7) + ' as 月07,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM8) + ' as 月08,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM9) + ' as 月09,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM10) + ' as 月10,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM11) + ' as 月11,'
	set	@agstrQuery = @agstrQuery + convert(varchar,@KaishiM12) + ' as 月12,'
	set	@agstrQuery = @agstrQuery + '''' + @SyubetuNm + ''' as 種別'
	set	@agstrQuery = @agstrQuery + ' FROM '	
	set	@agstrQuery = @agstrQuery + '	S_仕入月次実績F,M_店舗,M_企業食材,'
	
	-- 地区指定時
	if @SyuSyubetu = 0
		set	@agstrQuery = @agstrQuery + 'M_地区	'
	else
		set	@agstrQuery = @agstrQuery + 'M_業態	'
		
	set	@agstrWhere = 'WHERE '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD=' + convert(varchar,@KigyouCd) + ' AND '
	
	-- 店舗指定時
	if @TenpoCd <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.店舗CD IN (' + @TenpoCd + ') AND '

	set	@agstrWhere = @agstrWhere + '	M_店舗.企業CD=S_仕入月次実績F.企業CD AND'
	set	@agstrWhere = @agstrWhere + '	M_店舗.店舗CD=S_仕入月次実績F.店舗CD AND'

	-- 仕入先指定時
	if @selShiire <> '0'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入先CD=' + convert(varchar,@selShiire) + ' AND '

	-- 地区指定時
	if @SyuSyubetu = 0
		begin
			set	@agstrWhere = @agstrWhere + '	M_地区.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrWhere = @agstrWhere + '	M_地区.地区CD=M_店舗.地区CD AND'
		end
	else
		begin
			set	@agstrWhere = @agstrWhere + '	M_業態.企業CD=S_仕入月次実績F.企業CD AND'
			set	@agstrWhere = @agstrWhere + '	M_業態.業態CD=M_店舗.業態CD AND'
		end

	set	@agstrWhere = @agstrWhere + '	M_企業食材.企業CD=S_仕入月次実績F.企業CD AND'
	set	@agstrWhere = @agstrWhere + '	M_企業食材.企業食材CD=S_仕入月次実績F.企業食材CD AND'

	-- 分類指定時
	if @BunruiCd <> '0'
	BEGIN
		set	@agstrWhere = @agstrWhere + '	M_企業食材.大分類CD IN (' + @BunruiCd + ') AND'
	END
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 >= ''' + @KaishiYM1 + ''' AND '

	-- 期間指定対応 → 追加
	if @KaishiYM12 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM12 + ''''
	else if @KaishiYM11 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM11 + ''''
	else if @KaishiYM10 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM10 + ''''
	else if @KaishiYM9 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM9 + ''''
	else if @KaishiYM8 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM8 + ''''
	else if @KaishiYM7 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM7 + ''''
	else if @KaishiYM6 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM6 + ''''
	else if @KaishiYM5 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM5 + ''''
	else if @KaishiYM4 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM4 + ''''
	else if @KaishiYM3 <> '0000/00'

		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM3 + ''''
	else if @KaishiYM2 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM2 + ''''
	else if @KaishiYM1 <> '0000/00'
		set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.仕入年月 <= ''' + @KaishiYM1 + ''''


	set @agstrWhere = @agstrWhere + '   AND M_企業食材.企業食材名称 LIKE ''%' + @SyokuzaiNm + '%'' '
	if @SyokuzaiFrom <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD >= ''' + @SyokuzaiFrom + ''''
	if @SyokuzaiTo <> ''
		set	@agstrWhere = @agstrWhere + ' AND M_企業食材.企業食材CD <= ''' + @SyokuzaiTo + ''''

	set	@agstrWhere = @agstrWhere + ' group by '
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業CD,'
	set	@agstrWhere = @agstrWhere + '	S_仕入月次実績F.企業食材CD'

	-- 単価表示対応 → 追加
	set	@agstrWhere = @agstrWhere + '	) MAIN '
	set	@agstrWhere = @agstrWhere + '	LEFT JOIN ( '

	set	@agstrWhere = @agstrWhere + 'SELECT VM_企業店舗食材.企業CD,VM_企業店舗食材.企業食材CD, '

	if @Honbu = 3 
	    begin
		set	@agstrWhere = @agstrWhere + 'AVG(CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 本部旧売価 ELSE 本部新売価 END END) AS 単価 '
	    end
	else
	    begin
		set	@agstrWhere = @agstrWhere + 'AVG(CASE WHEN 新仕入先開始日>''' + @NowYMD + ''' THEN '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END ELSE '
		set	@agstrWhere = @agstrWhere + 'CASE WHEN 新新単価開始日>''' + @NowYMD + ''' THEN 店舗旧売価 ELSE 店舗新売価 END END) AS 単価 '
	    end

	set	@agstrWhere = @agstrWhere + 'FROM VM_企業店舗食材 '
	set	@agstrWhere = @agstrWhere + 'LEFT JOIN M_店舗 ON VM_企業店舗食材.企業CD=M_店舗.企業CD '
	set	@agstrWhere = @agstrWhere + 'AND VM_企業店舗食材.店舗CD=M_店舗.店舗CD '
	set	@agstrWhere = @agstrWhere + 'GROUP BY VM_企業店舗食材.企業CD,VM_企業店舗食材.企業食材CD) '
	set	@agstrWhere = @agstrWhere + 'SUB '
	set	@agstrWhere = @agstrWhere + '	ON  SUB.企業CD = MAIN.企業CD '
	set	@agstrWhere = @agstrWhere + '   AND SUB.企業食材CD=MAIN.企業食材CD '

	execute(@agstrQuery+@agstrWhere)

	SET @intError = @@error
		/* エラー時処理*/
	IF @intError <> 0  GOTO Error_RollBack

	
end


/*----------------*/
/* 正常終了時の処理  */
/*----------------*/
/* コミット */
COMMIT TRANSACTION		
RETURN 0 	


/*--------------*/
/* エラー時の処理  */
/*-------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION
RETURN @intError



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

