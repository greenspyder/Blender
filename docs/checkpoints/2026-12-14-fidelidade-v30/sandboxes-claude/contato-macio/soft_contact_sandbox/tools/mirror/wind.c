// Número de enrolamento generalizado (Jacobson et al. 2013) + distância ponto-triângulo.
// Usado só para MEDIR interpenetração entre massas (não faz parte do runtime).
#include <math.h>

static double dot3(const double*a,const double*b){return a[0]*b[0]+a[1]*b[1]+a[2]*b[2];}
static void sub3(const double*a,const double*b,double*o){o[0]=a[0]-b[0];o[1]=a[1]-b[1];o[2]=a[2]-b[2];}
static void cross3(const double*a,const double*b,double*o){o[0]=a[1]*b[2]-a[2]*b[1];o[1]=a[2]*b[0]-a[0]*b[2];o[2]=a[0]*b[1]-a[1]*b[0];}
static double clampd(double x,double a,double b){return x<a?a:(x>b?b:x);}

// distância ao quadrado ponto-triângulo (Ericson, Real-Time Collision Detection 5.1.5)
static double pt_tri_d2(const double*p,const double*a,const double*b,const double*c){
  double ab[3],ac[3],ap[3],bp[3],cp[3],q[3];
  sub3(b,a,ab);sub3(c,a,ac);sub3(p,a,ap);
  double d1=dot3(ab,ap),d2=dot3(ac,ap);
  if(d1<=0&&d2<=0){sub3(p,a,q);return dot3(q,q);}
  sub3(p,b,bp);double d3=dot3(ab,bp),d4=dot3(ac,bp);
  if(d3>=0&&d4<=d3){sub3(p,b,q);return dot3(q,q);}
  double vc=d1*d4-d3*d2;
  if(vc<=0&&d1>=0&&d3<=0){double v=d1/(d1-d3);double x[3]={a[0]+v*ab[0],a[1]+v*ab[1],a[2]+v*ab[2]};sub3(p,x,q);return dot3(q,q);}
  sub3(p,c,cp);double d5=dot3(ab,cp),d6=dot3(ac,cp);
  if(d6>=0&&d5<=d6){sub3(p,c,q);return dot3(q,q);}
  double vb=d5*d2-d1*d6;
  if(vb<=0&&d2>=0&&d6<=0){double w=d2/(d2-d6);double x[3]={a[0]+w*ac[0],a[1]+w*ac[1],a[2]+w*ac[2]};sub3(p,x,q);return dot3(q,q);}
  double va=d3*d6-d5*d4;
  if(va<=0&&(d4-d3)>=0&&(d5-d6)>=0){double w=(d4-d3)/((d4-d3)+(d5-d6));double bc[3];sub3(c,b,bc);double x[3]={b[0]+w*bc[0],b[1]+w*bc[1],b[2]+w*bc[2]};sub3(p,x,q);return dot3(q,q);}
  double den=1.0/(va+vb+vc);double v=vb*den,w=vc*den;
  double x[3]={a[0]+ab[0]*v+ac[0]*w,a[1]+ab[1]*v+ac[1]*w,a[2]+ab[2]*v+ac[2]*w};sub3(p,x,q);return dot3(q,q);
}

// Para cada ponto: winding number w (≈1 dentro, ≈0 fora) e distância à superfície.
void inside_depth(const double*P,int nP,const double*V,const long*F,int nF,double*wout,double*dout){
  for(int i=0;i<nP;i++){
    const double*p=P+3*i; double w=0, best=1e30;
    for(int f=0;f<nF;f++){
      const double*A=V+3*F[3*f],*B=V+3*F[3*f+1],*C=V+3*F[3*f+2];
      double a[3],b[3],c[3];sub3(A,p,a);sub3(B,p,b);sub3(C,p,c);
      double la=sqrt(dot3(a,a)),lb=sqrt(dot3(b,b)),lc=sqrt(dot3(c,c));
      double bc[3];cross3(b,c,bc);
      double num=dot3(a,bc);
      double den=la*lb*lc+dot3(a,b)*lc+dot3(b,c)*la+dot3(c,a)*lb;
      w+=2.0*atan2(num,den);
      double d2=pt_tri_d2(p,A,B,C); if(d2<best)best=d2;
    }
    wout[i]=w/(4.0*M_PI); dout[i]=sqrt(best);
  }
}

// Interseções de raios paralelos a +x com a malha: devolve min e max x de acerto (ou NaN).
void ray_x_hits(const double*O,int nR,const double*V,const long*F,int nF,double*xmin,double*xmax){
  for(int i=0;i<nR;i++){
    double y=O[3*i+1], z=O[3*i+2]; double mn=1e30,mx=-1e30; int hit=0;
    for(int f=0;f<nF;f++){
      const double*A=V+3*F[3*f],*B=V+3*F[3*f+1],*C=V+3*F[3*f+2];
      // projeção no plano yz, teste baricêntrico 2D
      double y0=A[1],z0=A[2],y1=B[1],z1=B[2],y2=C[1],z2=C[2];
      double det=(y1-y0)*(z2-z0)-(y2-y0)*(z1-z0); if(fabs(det)<1e-18)continue;
      double l1=((y-y0)*(z2-z0)-(y2-y0)*(z-z0))/det;
      double l2=((y1-y0)*(z-z0)-(y-y0)*(z1-z0))/det;
      double l0=1-l1-l2; if(l0<0||l1<0||l2<0)continue;
      double x=l0*A[0]+l1*B[0]+l2*C[0]; hit=1; if(x<mn)mn=x; if(x>mx)mx=x;
    }
    xmin[i]=hit?mn:NAN; xmax[i]=hit?mx:NAN;
  }
}

// Raster da união de triângulos projetados (x,y) -> máscara uint8 (centro de pixel). Só para MEDIR silhueta.
void raster_tris(const double*V2,const long*F,int nF,unsigned char*img,int W,int H,double x0,double y0,double px){
  for(int f=0;f<nF;f++){
    double ax=(V2[2*F[3*f]]-x0)/px, ay=(V2[2*F[3*f]+1]-y0)/px;
    double bx=(V2[2*F[3*f+1]]-x0)/px, by=(V2[2*F[3*f+1]+1]-y0)/px;
    double cx=(V2[2*F[3*f+2]]-x0)/px, cy=(V2[2*F[3*f+2]+1]-y0)/px;
    double area=(bx-ax)*(cy-ay)-(cx-ax)*(by-ay); if(fabs(area)<1e-12)continue;
    double mnx=fmin(ax,fmin(bx,cx)),mxx=fmax(ax,fmax(bx,cx)),mny=fmin(ay,fmin(by,cy)),mxy=fmax(ay,fmax(by,cy));
    int i0=(int)floor(mnx),i1=(int)ceil(mxx),j0=(int)floor(mny),j1=(int)ceil(mxy);
    if(i0<0)i0=0; if(j0<0)j0=0; if(i1>W-1)i1=W-1; if(j1>H-1)j1=H-1;
    for(int j=j0;j<=j1;j++){double y=j+0.5; for(int i=i0;i<=i1;i++){double x=i+0.5;
      double w0=(bx-x)*(cy-y)-(cx-x)*(by-y), w1=(cx-x)*(ay-y)-(ax-x)*(cy-y), w2=(ax-x)*(by-y)-(bx-x)*(ay-y);
      if(area<0){w0=-w0;w1=-w1;w2=-w2;}
      if(w0>=0&&w1>=0&&w2>=0) img[j*W+i]=255; }}
  }
}
