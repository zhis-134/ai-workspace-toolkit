import React from 'react';
import {AbsoluteFill, Audio, Composition, interpolate, registerRoot, Sequence, staticFile, useCurrentFrame} from 'remotion';

const cyan = '#22D3EE';
const orange = '#FFAB64';
const rise = (frame, delay) => interpolate(frame, [delay, delay + 12], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});

const Card = ({index, label, detail, active, frame}) => {
  const progress = rise(frame, 8 + index * 6);
  return <div style={{opacity:progress,transform:'translateY(' + (1-progress)*45 + 'px)',background:'#18293C',border:'2px solid #30465C',padding:'36px 38px',borderRadius:28,display:'flex',alignItems:'center',gap:32}}>
    <div style={{fontSize:47,color:active?cyan:orange,fontFamily:'Consolas'}}>0{index+1}</div>
    <div style={{fontSize:50,fontWeight:700}}>{label}</div>
    <div style={{fontSize:35,color:'#BACADC',marginLeft:'auto'}}>{detail}</div>
  </div>;
};

const Scene = ({active, line, file}) => {
  const frame = useCurrentFrame();
  const rows = active ? [['项目目标','要做什么'],['失败记录','哪些路走不通'],['下一步','从哪里继续']] : [['源代码','文件还在'],['历史决策','未必可见'],['待办事项','从哪开始？']];
  return <AbsoluteFill style={{padding:'165px 84px',opacity:rise(frame,0)}}>
    <Audio src={staticFile(file)}/>
    <div style={{fontSize:34,letterSpacing:5,color:cyan,fontWeight:700}}>AI 工作台　/　项目记忆</div>
    <div style={{marginTop:105,fontSize:104,fontWeight:900,lineHeight:1.34}}>
      {active?'给下一次对话':'写了七天代码'}<br/><span style={{color:active?cyan:orange}}>{active?'留一份交接包':'又要从头讲？'}</span>
    </div>
    <div style={{marginTop:135,display:'grid',gap:26}}>{rows.map(([label,detail],index)=><Card key={label} {...{index,label,detail,active,frame}}/>)}</div>
    <div style={{marginTop:75,fontSize:35,color:'#9FB5CB'}}>{active?'保存　→　恢复　→　验证':'文件还在 ≠ 能看到全部历史'}</div>
    <div style={{position:'absolute',bottom:285,left:75,right:75,textAlign:'center',fontSize:47,fontWeight:600,lineHeight:1.55,whiteSpace:'pre-line'}}>{line}</div>
  </AbsoluteFill>;
};

const Sample = () => {
  const frame = useCurrentFrame();
  return <AbsoluteFill style={{background:'radial-gradient(circle at 93% 8%, #15364B, #101827 45%)',color:'#F8FAFC',fontFamily:'Microsoft YaHei, sans-serif'}}>
    <Sequence durationInFrames={150}><Scene active={false} file="first.wav" line={'写了七天代码，换个对话，\n又要从头讲？'}/></Sequence>
    <Sequence from={150}><Scene active file="next.wav" line={'把目标、失败记录和下一步，\n写进交接包。'}/></Sequence>
    <div style={{position:'absolute',left:84,bottom:188,height:7,background:cyan,width:912*(frame+1)/300}}/>
  </AbsoluteFill>;
};

const Root = () => <Composition id="Sample" component={Sample} durationInFrames={300} fps={30} width={1080} height={1920}/>;
registerRoot(Root);
